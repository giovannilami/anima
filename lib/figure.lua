-- Lines as shapes: geometry, meeting forecast and generation.
-- Pure functions on plain tables; nothing here touches params or playback.
local C = include('anima/lib/constants')
local W,H = C.CANVAS_LENGTH,C.CANVAS_HEIGHT
local F = {}
-- Clockwise from "right". Screen and Grid rows grow downwards.
F.angles = {{1,0},{1,1},{0,1},{-1,1},{-1,0},{-1,-1},{0,-1},{1,-1}}
F.MIN_LENGTH = 2
F.FORECAST_BARS = 8
F.RANDOM_ATTEMPTS = 8
F.ATTEMPTS = 60
local TICKS_PER_BAR = 32

local function wrap(value,size) return (value-1)%size+1 end
local function cell(step) return (step.y-1)*W+step.x end
F.cell = cell

-- Longest line that a Grid could draw in this direction.
function F.maxLength(angle) return F.angles[angle][2]==0 and W or H end

function F.steps(line)
  local d,steps = F.angles[line.angle],{}
  for i=0,line.length-1 do
    steps[i+1] = {x=wrap(line.x+d[1]*i,W),y=wrap(line.y+d[2]*i,H)}
  end
  return steps
end

-- Moved lines can continue past an edge, so the direction is read modulo.
function F.read(steps)
  local first,second = steps[1],steps[2]
  local angle = 1
  if second then
    for i,d in ipairs(F.angles) do
      if wrap(first.x+d[1],W)==second.x and wrap(first.y+d[2],H)==second.y then angle=i;break end
    end
  end
  return {x=first.x,y=first.y,angle=angle,length=#steps}
end

-- Forecast meetings from the given playback states, without chance, mute or
-- LFO. A meeting is a lit cell reached by two or more lines on one tick.
-- line: {cells, div, direction, index, count, directionStep, reset}
function F.forecast(lines,lit,bars)
  local ticks = (bars or F.FORECAST_BARS)*TICKS_PER_BAR
  local visits,meetings = {},0
  local seed = 7919
  for _,line in ipairs(lines) do
    local index,length = line.index or 1,#line.cells
    local dstep,reset = line.directionStep or 1,line.reset
    local count = (line.count or 1)%line.div
    local first = count==0 and 0 or line.div-count
    for tick=first,ticks-1,line.div do
      if length<=1 then index=1
      elseif line.direction==C.DIRECTION_REVERSE then index=(index-2)%length+1
      elseif line.direction==C.DIRECTION_PENDULUM then
        local nextIndex=index+dstep
        if nextIndex>length or nextIndex<1 then dstep=-dstep;nextIndex=index+dstep end
        index=nextIndex
      elseif line.direction==C.DIRECTION_RANDOM then
        seed=seed*48271%2147483647;index=seed%length+1
      else index=index%length+1 end
      if reset then index=1;reset=false end
      local position=line.cells[index]
      if lit[position] then
        local key=tick*128+position
        local seen=(visits[key] or 0)+1
        visits[key]=seen
        if seen==2 then meetings=meetings+1 end
      end
    end
  end
  return meetings/(bars or F.FORECAST_BARS)
end

local function randomLine(rng,low,high)
  local angle=rng(#F.angles)
  local limit=math.min(high,F.maxLength(angle))
  local length=rng(math.min(low,limit),limit)
  local d=F.angles[angle]
  local function start(delta,size)
    local span=(length-1)*math.abs(delta)
    local value=rng(1,size-span)
    return delta<0 and value+span or value
  end
  return {x=start(d[1],W),y=start(d[2],H),angle=angle,length=length}
end

-- Shared cells between a set of cells and one list of cells.
local function shared(cells,other)
  local own,found={},{}
  for _,position in ipairs(cells) do own[position]=true end
  for _,position in ipairs(other) do if own[position] then found[position]=true end end
  return found
end
local function size(set) local n=0;for _ in pairs(set) do n=n+1 end;return n end

local function cellsOf(steps)
  local cells={};for i,step in ipairs(steps) do cells[i]=cell(step) end;return cells
end
F.cellsOf=cellsOf

-- Exactly `hits` steps sound; the crossings are lit first.
local function choose(rng,cells,hits,crossings)
  local order,mask={},{}
  for i=1,#cells do mask[i]=false;order[i]=i end
  for i=#order,2,-1 do local j=rng(i);order[i],order[j]=order[j],order[i] end
  local left=math.min(hits,#cells)
  for pass=1,2 do
    for _,i in ipairs(order) do
      if left>0 and not mask[i] and (pass==2 or crossings[cells[i]]) then mask[i]=true;left=left-1 end
    end
  end
  return mask
end

local function newLine(rng,others,options,needCrossing)
  local line,steps,cells,crossings
  for attempt=1,40 do
    line=randomLine(rng,options.shortest,options.longest)
    steps=F.steps(line);cells=cellsOf(steps);crossings={}
    local crosses,overlaps=false,false
    for _,other in ipairs(others) do
      local found=shared(cells,other.cells)
      local n=size(found)
      -- One common cell is a crossing. More is two lines on the same rail.
      if n==1 then crosses=true elseif n>1 then overlaps=true end
      for position in pairs(found) do crossings[position]=true end
    end
    if not overlaps and (crosses or not needCrossing) then break end
  end
  return steps,cells,crossings
end

-- options: goal (meetings per bar), shortest, longest, rng.
-- tracks: one table per new line {hits, rates (list of rate indices), direction}
-- options.pause, when given, runs between attempts so the clock can go on.
-- fixed: lines that stay, in forecast format; lit: the cells they light.
-- Random figures come first; the closest one is then improved line by line.
function F.generate(tracks,options,fixed,lit)
  local rng=options.rng or math.random
  local best,bestDistance
  local function draw(track,others)
    local steps,cells,crossings=newLine(rng,others,options,options.goal>0 and #others>0)
    local rate=track.rates[rng(#track.rates)]
    local div=C.RATE_TICK_DIVS[rate]
    -- A generated line starts on the beat, from its first step.
    return {steps=steps,mask=choose(rng,cells,track.hits,crossings),rate=rate,
      cells=cells,div=div,direction=track.direction,index=1,count=div,directionStep=1,reset=true}
  end
  for attempt=1,F.ATTEMPTS do
    local result={}
    local rework=attempt>F.RANDOM_ATTEMPTS and rng(#tracks) or nil
    for t,track in ipairs(tracks) do
      if rework and t~=rework then result[t]=best[t]
      else
        local others={}
        for _,line in ipairs(fixed or {}) do others[#others+1]=line end
        for i=1,#tracks do
          local line=result[i] or (rework and i~=t and best[i])
          if line then others[#others+1]=line end
        end
        result[t]=draw(track,others)
      end
    end
    local lines,combined={},{}
    for position,value in pairs(lit or {}) do combined[position]=value end
    for _,line in ipairs(fixed or {}) do lines[#lines+1]=line end
    for _,line in ipairs(result) do
      lines[#lines+1]=line
      for i,position in ipairs(line.cells) do if line.mask[i] then combined[position]=true end end
    end
    result.meetings=F.forecast(lines,combined)
    local distance=math.abs(result.meetings-options.goal)
    if not best or distance<bestDistance then best,bestDistance=result,distance end
    if bestDistance<=(options.goal==0 and 0 or 0.25) then break end
    if options.pause then options.pause() end
  end
  return best
end
return F
