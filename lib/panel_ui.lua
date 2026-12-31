-- The norns pages, with and without a Grid. Titles, readout columns and the line of
-- held-key hints follow debito, so the scripts read alike.
local C = include('anima/lib/constants')
local Figure = include('anima/lib/figure')
local Panel = include('anima/lib/panel')
local U = {}
local names={'C','C#','D','D#','E','F','F#','G','G#','A','A#','B'}
local arrows={'right','down-right','down','down-left','left','up-left','up','up-right'}

local function text(x,y,value,level,right)
  screen.level(level or 15);screen.move(x,y)
  if right then screen.text_right(tostring(value)) else screen.text(tostring(value)) end
end
local function rect(x,y,w,h,level) screen.level(level);screen.rect(x,y,w,h);screen.fill() end
local original=''
local function title(left,right) text(4,8,left..original);if right then text(125,8,right,10,true) end end
local function noteName(a,step,seq)
  local note=(a.notes[Figure.cell(step)] or 0)+seq.transpose
  return names[note%12+1]..(math.floor(note/12)-1)
end
local function footer(p,left,right)
  local save=p.animator.saveStatus
  text(4,62,p:currentStatus() or (save and save.text) or left)
  if right and not p:currentStatus() then text(125,62,right,12,true) end
end
local function perBar(p) return string.format('%.1f/bar',p:forecast()) end

-- The drawing area of Canvas, between title and footer.
local TOP,BOTTOM=10,54
local function place(c) return math.floor(4+(c.x-1)*7.5),11+(c.y-1)*6 end
local function clipped(x,y,w,h,level)
  local right,bottom=math.min(128,x+w),math.min(BOTTOM,y+h)
  x,y=math.max(0,x),math.max(TOP,y)
  if right>x and bottom>y then rect(x,y,right-x,bottom-y,level) end
end
-- A meeting must read at a glance and never pass for a playhead: lines across
-- the whole screen, or a square that spreads. Both fade.
local function meeting(hit,crosshair)
  local x,y=place(hit.c)
  if not crosshair then
    local r=6+math.floor(hit.age*9);local side=2*r
    local left,top,level=x+3-r,y+3-r,15-math.floor(hit.age*9)
    clipped(left,top,side,1,level);clipped(left,top+side-1,side,1,level)
    clipped(left,top,1,side,level);clipped(left+side-1,top,1,side,level)
  end
  clipped(x-1,y-1,8,8,0);clipped(x,y,6,6,15)
end

local function canvas(p)
  local a=p.animator
  title((p.isPlaying() and 'canvas' or 'canvas stop')..(p:waiting() and ' *' or ''),p.all and 'all' or 'V'..p.voice)
  local now=p.time()
  local cells={}
  for i,seq in ipairs(a.sequencers) do
    local chosen=p.all or i==p.voice
    for n,step in ipairs(seq.steps) do
      local position=Figure.cell(step)
      local c=cells[position] or {x=step.x,y=step.y,level=0};cells[position]=c
      local lit=a.on[position]>0
      c.lit=lit
      c.level=math.max(c.level,lit and (chosen and 10 or 5) or (chosen and 5 or 3))
      if n==seq.index then c.head=math.max(c.head or 0,chosen and 15 or 11) end
    end
  end
  -- Crosshair lines go under the figure, everything else above it.
  local hits,crosshair={},params:get('anima_mark')==1
  if p.isPlaying() then
    for position,c in pairs(cells) do
      local age=(now-(p.meetings[position] or -1))/Panel.MARK_TIME
      if age>=0 and age<1 then hits[#hits+1]={c=c,age=age} end
    end
  end
  if crosshair then
    for _,hit in ipairs(hits) do
      local x,y=place(hit.c)
      local level=15-math.floor(hit.age*12)
      clipped(0,y+2,128,2,level);clipped(x+2,TOP,2,BOTTOM-TOP,level)
    end
  end
  for _,c in pairs(cells) do
    local x,y=place(c)
    if c.head then rect(x+1,y+1,4,4,c.head)
    elseif c.lit then rect(x+2,y+2,3,2,c.level)
    else rect(x+2,y+2,2,1,c.level) end
  end
  for _,hit in ipairs(hits) do meeting(hit,crosshair) end
  if p.k1 then
    text(4,62,'E2 meet '..params:get('anima_meetings'));text(125,62,'E3 lines '..params:get('anima_lines'),15,true)
  elseif #a.sequencers==0 then
    if p.hasGrid() then text(4,28,'Hold 2 pads to draw');text(4,40,'a straight line: -- | /') end
    footer(p,'K3 generate')
  else footer(p,p.isPlaying() and 'meetings' or 'K1+K2 play',perBar(p)) end
end

local function material(p)
  local a,seq=p.animator,p:sequence()
  title('material','V'..p.voice..(p:waiting() and '*' or ''))
  if not seq then text(4,30,'empty',8);footer(p,'K3 generate');return end
  local low,high=math.huge,-math.huge
  for _,s in ipairs(seq.steps) do local n=a.notes[Figure.cell(s)] or 0;low=math.min(low,n);high=math.max(high,n) end
  local crossed={}
  for i,other in ipairs(a.sequencers) do
    if i~=p.voice then for _,s in ipairs(other.steps) do crossed[Figure.cell(s)]=true end end
  end
  local baseline=27
  for i,s in ipairs(seq.steps) do
    local position=Figure.cell(s)
    local x=5+(i-1)*7+math.floor((i-1)/4)*3
    if a.on[position]>0 then
      local height=3+math.floor(((a.notes[position] or 0)-low)/math.max(1,high-low)*9)
      rect(x,baseline-height,5,height,i==p.step and 15 or 10)
    else rect(x+1,baseline-1,2,1,5) end
    if i==seq.index then rect(x+1,baseline-15,2,2,15) end
    if i==p.step then rect(x-1,baseline+2,7,1,15);rect(x-1,baseline+1,1,1,15);rect(x+5,baseline+1,1,1,15) end
    -- A cross below marks a cell shared with another line.
    if crossed[position] then rect(x+1,baseline+5,3,1,12);rect(x+2,baseline+4,1,3,12) end
  end
  -- The segment in the space it shares with the others.
  for i,other in ipairs(a.sequencers) do
    if i~=p.voice then for _,s in ipairs(other.steps) do rect(4+(s.x-1)*2,37+(s.y-1)*2,1,1,4) end end
  end
  for i,s in ipairs(seq.steps) do rect(4+(s.x-1)*2,37+(s.y-1)*2,2,2,i==seq.index and 15 or 8) end
  local line=Figure.read(seq.steps)
  text(125,42,C.RATE_LABELS[seq.rate]..'  '..arrows[line.angle],8,true)
  if p.k1 then text(42,53,'E2 len '..seq.length);text(125,53,'E3 row',15,true)
  elseif p.down[2] then
    text(42,53,'E2 '..C.RATE_LABELS[seq.rate]);text(125,53,'E3 hits '..params:get('anima_hits'..p.voice),15,true)
  elseif p.down[3] then text(42,53,'E2 ch '..seq.probability..'%');text(125,53,'E3 angle',15,true)
  else text(42,53,'ch '..(seq.probabilityEnabled and seq.probability..'%' or 'off'),8);text(125,53,perBar(p),8,true) end
  local step=seq.steps[p.step]
  footer(p,string.format('%02d/%02d',p.step,seq.length),
    (a.on[Figure.cell(step)]>0 and '' or 'rest ')..noteName(a,step,seq))
end

local function list(rows,current,first)
  for row=0,4 do
    local entry=rows[first+row]
    if entry then
      local y=18+row*9;local level=first+row==current and 15 or 8
      if first+row==current then rect(2,y-5,1,4,15) end
      text(6,y,entry[1],level)
      -- Long voice and route names end before the label starts.
      local value=tostring(entry[2])
      if screen.text_extents then
        while #value>1 and (screen.text_extents(value) or 0)>74 do value=value:sub(1,-2) end
      end
      text(125,y,value,level,true)
    end
  end
end

-- Rate, chance and ratchet stay in sight while choosing what a meeting does.
local function summary(p,seq)
  local mod=p.animator.modulation
  local live=mod and mod:preview(seq,p.voice) or seq
  return C.RATE_LABELS[live.rate]..'  '..(seq.probabilityEnabled and 'P'..live.probability..'%' or 'Poff')..'  '..
    (seq.ratchetEnabled and 'R'..live.ratchet or seq.rhythm==3 and 'R'..live.ratchet..' int' or 'Roff')
end
-- Moving destinations that may be scrolled out of the list. * marks a hold.
local extraTargets={{'octave','O'},{'transpose','T'},{'duration','L'},{'velocity','V'}}
local function extras(p,seq)
  local mod=p.animator.modulation;if not mod then return '' end
  local parts,live={},mod:preview(seq,p.voice)
  for _,pair in ipairs(extraTargets) do
    local key,label=pair[1],pair[2]
    if mod:mapped(seq,key) then
      local value=live[key]
      if key=='octave' or key=='transpose' then value=string.format('%+d',value) end
      parts[#parts+1]=label..value..(mod:frozen(p.voice,key) and '*' or '')
    end
  end
  return table.concat(parts,' ')
end

local function fields(p)
  local seq=p:sequence()
  title(Panel.pages[p.page],'V'..p.voice)
  if not seq then text(4,30,'empty',8);footer(p,'canvas: K3 generates');return end
  local rows,available={},p:fields()
  for i,field in ipairs(available) do
    rows[i]={field.label,p:value(field,seq)}
  end
  local current=util.clamp(p.field[p.page],1,#rows)
  list(rows,current,util.clamp(current-3,1,math.max(1,#rows-4)))
  local met=p.time()-(p.lineMeetings[seq.editId] or -1)<0.25
  local moving=p.page==Panel.LINES and extras(p,seq) or ''
  local left=p.page==Panel.LINES and (moving~='' and moving or met and 'meeting' or 'K2 reset') or summary(p,seq)
  footer(p,left,available[current].press and #moving<17 and 'K3 switch' or nil)
end

local function memory(p)
  title('memory')
  local history=p.animator.history
  local stored=p.animator.snapshots[p.snapshot]
  list({{'Snapshot',p.snapshot..(stored and ' stored' or ' empty')},
    {'Undo',#history.undoStack>0 and #history.undoStack or '-'},
    {'Redo',#history.redoStack>0 and #history.redoStack or '-'},
    {'Clear',#p.animator.sequencers..' lines'}},p.field[5],1)
  footer(p,p.field[5]==1 and 'K3 recall' or 'K3 apply',p.field[5]==1 and 'K1+K3 store' or nil)
end

-- Held pads take the screen over: page choice, or one line's drawing.
local function held(grid,levels)
  if grid.navHeld then
    text(4,12,'SELECT PAGE');text(4,28,'13 canvas   14 lines');text(4,40,'15 intersections')
    text(4,58,'hold corner + press page',5)
    return true
  elseif grid.previewKey then
    text(4,7,'TRACK '..grid.selected,5)
    for position,level in pairs(levels) do
      local x,y=(position-1)%16+1,math.ceil(position/16)
      rect(x*5+22,y*5+6,3,3,level)
    end
    text(4,60,'release 15: parameters',5)
    return true
  end
end

local pages={canvas,material,fields,fields,memory}
function U.redraw(p)
  p:refresh()
  local playback=p.animator.originalPlayback
  original=playback and playback.enabled and ' ORIG' or ''
  screen.clear();screen.font_size(8)
  if not held(p.animator.grid,p.animator.stepLevels) then pages[p.page](p) end
  screen.update()
end
return U
