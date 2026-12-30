-- Screens for playing without a Grid. Titles, readout columns and the line of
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
local function title(left,right) text(4,8,left);if right then text(125,8,right,10,true) end end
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
  for position,c in pairs(cells) do
    local x,y=4+(c.x-1)*7.5,11+(c.y-1)*6
    x=math.floor(x)
    if c.head then rect(x+1,y+1,4,4,c.head)
    elseif c.lit then rect(x+2,y+2,3,2,c.level)
    else rect(x+2,y+2,2,1,c.level) end
    local met=p.meetings[position]
    if met and now-met<0.25 and now>=met then
      rect(x,y,6,1,15);rect(x,y+5,6,1,15);rect(x,y,1,6,15);rect(x+5,y,1,6,15)
    end
  end
  if p.k1 then
    text(4,62,'E2 meet '..params:get('anima_meetings'));text(125,62,'E3 lines '..params:get('anima_lines'),15,true)
  elseif #a.sequencers==0 then footer(p,'K3 generate')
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
    text(42,53,'E2 '..C.RATE_LABELS[seq.rate]);text(125,53,'E3 hits '..(p.voice<=4 and params:get('anima_hits'..p.voice) or '-'),15,true)
  elseif p.down[3] then text(42,53,'E2 ch '..Panel.chance(seq)..'%');text(125,53,'E3 angle',15,true)
  else text(42,53,'ch '..Panel.chance(seq)..'%',8);text(125,53,perBar(p),8,true) end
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

local function fields(p)
  local seq=p:sequence()
  title(Panel.pages[p.page],'V'..p.voice)
  if not seq then text(4,30,'empty',8);footer(p,'canvas: K3 generates');return end
  local rows,available={},p:fields()
  local mod=p.animator.modulation
  for i,field in ipairs(available) do
    local value=field.read(seq,p)
    if field.key and mod and mod:mapped(seq,field.key) then
      local live=mod:preview(seq,p.voice)[field.key]
      value='LFO '..(field.key=='rate' and C.RATE_LABELS[live] or live)
    end
    rows[i]={field.label,value}
  end
  local current=util.clamp(p.field[p.page],1,#rows)
  list(rows,current,util.clamp(current-3,1,math.max(1,#rows-4)))
  local met=p.time()-(p.lineMeetings[seq.editId] or -1)<0.25
  footer(p,seq.muted and 'muted' or (met and 'meeting' or 'K2 reset'),available[current].press and 'K3 switch' or nil)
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

local pages={canvas,material,fields,fields,memory}
function U.redraw(p)
  p:refresh()
  screen.clear();screen.font_size(8)
  pages[p.page](p)
  screen.update()
end
return U
