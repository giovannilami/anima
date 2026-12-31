-- Playing without a Grid. Usage: lua tests/panel.lua /path/to/norns /writable/data
-- Reuses the device simulations of tests/runtime.lua, up to script loading.
local source=assert(io.open('tests/runtime.lua')):read('*a')
local prelude=source:sub(1,assert(source:find("dofile('anima.lua')",1,true))-1)
local function start(withGrid)
  package.loaded.textentry=nil;package.loaded.fileselect=nil
  assert(load(prelude..[[
    now=100;util.time=function() return now end
    beats=0;clock.get_beats=function() return beats end
    -- Tasks stay addressable: 1 pulse, 2 patterns in grid mode.
    allTasks=tasks;device=gridDevice;frames=function() return gridFrames end
    texts=function() return screenTexts end
    screen.text_right=screen.text;screen.text_center=screen.text
    log=audioLog
    midiSent=midiLog
    loadDoodle=function(path) params:lookup_param('load'):bang();loadCallback(path) end
    saveDoodle=function(name) _menu={rebuild_params=function() end};params:lookup_param('save'):bang();return saveCallback(name) end
  ]]..(withGrid and '' or 'gridDevice.device=nil'),'@prelude','t',_G))()
  local realInclude=include
  modules={}
  include=function(path) local m=realInclude(path);modules[path]=m;return m end
  -- The script keeps animator local; its LFO setup receives it.
  local Parameters=include('anima/lib/parameters')
  local base=include
  include=function(path)
    local m=base(path)
    if path=='anima/lib/animator' then theAnimator=m end
    return m
  end
  math.randomseed(1)
  dofile('anima.lua');init()
  return theAnimator
end
local function shown(value)
  for _,t in ipairs(texts()) do if t==value then return true end end
  return false
end
local function pulseTask()
  for id=1,60 do local t=allTasks[id]
    if t and coroutine.status(t)=='suspended' and debug.getinfo(t,1,'S') and debug.traceback(t):find('pulse') and not debug.traceback(t):find('PatternManager') then return t end
  end
  error('no pulse')
end
local pulser
-- Runs the background search, one attempt per resume, for `n` rounds.
local function search(n)
  for _=1,n do
    if not theAnimator.panel.searching then return end
    for id=1,#allTasks+400 do local t=allTasks[id]
      if t and t~=pulser and coroutine.status(t)=='suspended' and debug.traceback(t):find('figure') then assert(coroutine.resume(t)) end
    end
  end
end
local function ticks(n) search(100);for _=1,n do beats=beats+1/8;now=now+1/16;assert(coroutine.resume(pulser)) end end
local function tap(n) key(n,1);now=now+0.1;key(n,0) end
local function hold(n,fn) key(n,1);fn();key(n,0) end
local function snapshotOf(a)
  local out={}
  for i,seq in ipairs(a.sequencers) do
    for n,s in ipairs(seq.steps) do out[#out+1]=i..':'..s.x..','..s.y..(a.on[(s.y-1)*16+s.x]>0 and '*' or '') end
  end
  return table.concat(out,' ')
end
local count=0
local function pass(name) count=count+1;print('PASS '..name) end

-- With a Grid: empty, running, and the same norns pages.
local a=start(true)
local p=a.panel
local function pad(x,y) device.key(x,y,1);device.key(x,y,0) end
local function gridPage(x) device.key(16,8,1);pad(x,8);device.key(16,8,0) end
assert(p.isPlaying() and shown('canvas') and shown('Hold 2 pads to draw') and #a.sequencers==0)
for row=1,2 do device.key(1,row,1);device.key(4,row,1);device.key(4,row,0);device.key(1,row,0) end
assert(#a.sequencers==2)
pass('a Grid at start opens an empty running Canvas')
-- Page and voice are shared, whichever side changes them.
gridPage(14);assert(a.grid.view==2 and p.page==3 and shown('lines'))
gridPage(15);assert(a.grid.view==3 and p.page==4 and shown('intersections'))
gridPage(13);assert(a.grid.view==1 and p.page==1)
for page,view in ipairs({1,1,2,3,1}) do
  assert(p.page==page and a.grid.view==view,'page '..page)
  hold(1,function() enc(1,1) end)
end
hold(1,function() enc(1,-3) end);assert(p.page==2);gridPage(13);assert(p.page==1,'Canvas pad leaves Material')
gridPage(14);pad(10,2);assert(p.voice==2 and params:get('seq2rate')==2)
enc(1,-1);assert(p.voice==1 and a.grid.selected==1)
pass('pads and encoders share page and voice')
-- Chance and ratchet: pads 6 and 7 and the screen use one switch and one value.
enc(2,-9);enc(2,2);enc(3,-15);assert(params:get('seq1probability')==60 and params:get('seq1probabilityEnabled')==2)
pad(7,1);assert(params:get('seq1probabilityEnabled')==1 and shown('60% off'))
tap(3);assert(params:get('seq1probabilityEnabled')==2 and shown('60%'))
pass('pads and K3 switch the same chance')
-- In Material the drawing pads keep their gesture and the screen follows.
hold(1,function() enc(1,-1) end);assert(p.page==2)
local before=a.on[16+3];pad(3,2)
assert(a.on[16+3]~=before and p.voice==2 and p.step==3)
pad(13,8);assert(a.on[16+3]==before,'undo pad')
pass('Material follows the drawing pads')
-- A held preview moves only its track; leaving the page by encoder ends it.
gridPage(15);device.key(15,2,1);assert(shown('TRACK 2'))
local y=a.sequencers[2].steps[1].y;enc(2,1);assert(a.sequencers[2].steps[1].y==y%7+1 and a.sequencers[1].steps[1].y==1)
hold(1,function() enc(1,-9) end);assert(p.page==1 and a.grid.view==1 and not a.grid.previewKey)
local lines=#a.sequencers;device.key(15,2,0);assert(#a.sequencers==lines and not shown('TRACK 2'))
pass('a held preview ends cleanly when the page changes')
-- Up to eight voices with a Grid.
for row=3,7 do device.key(8,row,1);device.key(11,row,1);device.key(11,row,0);device.key(8,row,0) end
enc(1,20);assert(p.voice==8);tap(3);while p:waiting() do pulser=pulseTask();ticks(1) end
assert(#a.sequencers==8)
enc(1,-20);tap(3);while p:waiting() do ticks(1) end;assert(#a.sequencers==4)
pad(13,8);assert(#a.sequencers==8,'the undo pad brings the drawing back')
pass('generation works beside drawing and the undo pad covers it')
cleanup()

-- Without one the generative pages open, with a silent figure ready.
a=start(false);pulser=pulseTask()
p=a.panel
assert(#a.sequencers==4 and shown('canvas stop') and #a.history.undoStack==0)
ticks(40);assert(#log==0,'starts at rest')
pass('no Grid opens a stopped generated figure of four lines')

-- Forecast and engine agree, from the first beat and in any later phase.
key(1,1);tap(2);key(1,0)
local Figure=modules['anima/lib/figure']
for trial=1,60 do
  p:generate(true)
  for i=1,4 do params:set('seq'..i..'direction',math.random(3)) end
  ticks(8+math.random(20))
  local lines,lit=a.forecastLines()
  local expected=Figure.forecast(lines,lit,4)*4
  local met=0;local keep=a.onMeeting;a.onMeeting=function() met=met+1 end
  for _=1,128 do a.count() end
  a.onMeeting=keep
  assert(met==expected,'forecast '..expected..' heard '..met)
end
for i=1,4 do params:set('seq'..i..'direction',1) end
pass('forecast equals the meetings of the real sequencer')

-- The first step of a new figure falls on the beat, for figure and one line.
p:generate(true);assert(p:waiting())
while p:waiting() do ticks(1) end
assert(math.floor(beats*8+0.5)%8==0)
for _,seq in ipairs(a.sequencers) do assert(seq.index==1) end
pass('a new figure waits for the beat and starts from its first steps')

-- One new line, chosen for where the other three will be.
params:set('anima_meetings',2)
local sum=0
for trial=1,40 do
  p:setVoice(1+trial%4);ticks(math.random(30))
  local rate=a.sequencers[p.voice].rate
  p:generate(false)
  while p:waiting() do ticks(1) end
  assert(#a.sequencers==4 and a.sequencers[p.voice].rate==rate)
  sum=sum+Figure.forecast(a.forecastLines())
end
assert(math.abs(sum/40-2)<0.6,'near the requested meetings, got '..sum/40)
pass('one line regenerates against the others, average '..sum/40 ..' for 2 requested')

-- Both marks reach well beyond a playhead, stay off title and footer, then fade.
do
  local drawn={}
  local rect,level=screen.rect,screen.level
  local lit=0
  screen.level=function(v) lit=v end
  screen.rect=function(x,y,w,h) if lit>0 then drawn[#drawn+1]={x,y,w,h} end end
  if not p.isPlaying() then hold(1,function() tap(2) end) end
  p:setPage(1)
  local step=a.sequencers[1].steps[1]
  local position=(step.y-1)*16+step.x
  local function widest(style,age)
    params:set('anima_mark',style);p.meetings={[position]=now-age};drawn={};redraw()
    local size=0
    for _,r in ipairs(drawn) do
      assert(r[1]>=0 and r[1]+r[3]<=128 and r[2]>=10 and r[2]+r[4]<=54,'mark leaves the drawing area')
      size=math.max(size,r[3],r[4])
    end
    return size
  end
  assert(widest(1,0.1)==128,'crosshair crosses the screen')
  assert(widest(2,0)<widest(2,0.4) and widest(2,0.4)>12,'ripple spreads')
  assert(widest(1,0.5)==4 and widest(2,0.5)==4,'marks fade')
  hold(1,function() tap(2) end);assert(not p.isPlaying() and widest(1,0.1)==4,'no mark lingers when stopped')
  hold(1,function() tap(2) end)
  p.meetings={};params:set('anima_mark',1);screen.rect,screen.level=rect,level
  pass('meetings are marked beyond the size of a playhead')
end

-- Asking for more meetings gives more.
local averages={}
for _,goal in ipairs{0,1,2,3,5} do
  params:set('anima_meetings',goal);local total=0
  for _=1,40 do p:generate(true);while p:waiting() do ticks(1) end;total=total+Figure.forecast(a.forecastLines()) end
  averages[#averages+1]=total/40
end
for i=2,#averages do assert(averages[i]>averages[i-1],table.concat(averages,' ')) end
pass('meetings follow the request 0 1 2 3 5: '..table.concat(averages,' '))

-- Pages: K1+E1, stopping at both ends.
hold(1,function() enc(1,-9) end);assert(p.page==1)
for page=2,5 do hold(1,function() enc(1,1) end);assert(p.page==page) end
hold(1,function() enc(1,3) end);assert(p.page==5)
hold(1,function() enc(1,-3) end);assert(p.page==2 and shown('material'))
pass('K1+E1 walks the five pages and stops at the ends')

-- Material: every shape edit is reversible and never lights other lines.
params:set('anima_meetings',2);p:generate(true);while p:waiting() do ticks(1) end
key(1,1);tap(2);key(1,0);assert(not p.isPlaying())
for voice=1,4 do
  p:setVoice(voice)
  local before=snapshotOf(a)
  for _=1,16 do enc(3,1) end
  assert(snapshotOf(a)==before,'a full turn on X changes nothing')
  hold(1,function() for _=1,7 do enc(3,1) end end)
  assert(snapshotOf(a)==before,'a full turn on Y changes nothing')
  local length=#a.sequencers[voice].steps
  hold(1,function() enc(2,-1) end)
  assert(#a.sequencers[voice].steps==math.max(2,length-1))
  if length>2 then hold(1,function() enc(2,1) end) end
  assert(snapshotOf(a)==before,'shortening and growing back restores the steps')
end
pass('moving a line across the others leaves every step as it was')
p:setVoice(1);enc(2,-20);assert(p.step==1)
local first=a.sequencers[1].steps[1];local cell=(first.y-1)*16+first.x
local lit=a.on[cell]>0
tap(2);assert((a.on[cell]>0)==not lit);tap(2);assert((a.on[cell]>0)==lit)
now=now+1;local still=snapshotOf(a)
key(2,1);now=now+0.6;key(2,0);assert(snapshotOf(a)==still,'long K2 is only a modifier')
local rate=a.sequencers[1].rate
hold(2,function() enc(2,1) end)
assert(a.sequencers[1].rate==rate+1 and params:get('seq1rate')==rate+1 and snapshotOf(a)==still)
hold(3,function() enc(2,-30) end);assert(params:get('seq1probability')==45 and params:get('seq1probabilityEnabled')==2)
hold(3,function() enc(2,90) end);assert(params:get('seq1probability')==100)
hold(3,function() for _=1,8 do enc(3,1);for _,s in ipairs(a.sequencers[1].steps) do assert(s.x>=1 and s.x<=16 and s.y>=1 and s.y<=7) end end end)
assert(#a.sequencers==4,'a used K3 does not generate')
pass('Material sculpts steps, rate, chance and angle')

-- Undo from the keys covers generation and shape.
before=snapshotOf(a);now=now+1
tap(3);assert(snapshotOf(a)~=before,'K3 redraws the line at once when stopped')
hold(1,function() tap(3) end);assert(snapshotOf(a)==before)
params:set('seq2velocity',55);p:generate(true)
hold(1,function() tap(3) end);assert(snapshotOf(a)==before and a.sequencers[2].velocity==55)
pass('K1+K3 undoes generation and keeps the sound settings')

-- Canvas: all lines, then one.
hold(1,function() enc(1,-9) end);enc(1,-9);assert(p.all)
local x1,x2=a.sequencers[1].steps[1].x,a.sequencers[2].steps[1].x
enc(3,1);assert(a.sequencers[1].steps[1].x==x1%16+1 and a.sequencers[2].steps[1].x==x2%16+1)
enc(1,2);assert(p.voice==2 and not p.all);enc(3,1)
assert(a.sequencers[1].steps[1].x==x1%16+1 and a.sequencers[2].steps[1].x==(x2+1)%16+1)
hold(1,function() enc(3,-2);enc(2,3) end);assert(params:get('anima_lines')==2 and params:get('anima_meetings')==5)
enc(1,-9);tap(3);assert(#a.sequencers==2)
params:set('anima_lines',4)
pass('Canvas moves all lines or one, and sets lines and meetings')
now=now+1;p:setVoice(3);p.all=false;tap(3);assert(#a.sequencers==3 and p.voice==3)
pass('K3 on an empty voice adds a line')

-- Lines and Intersections edit the same parameters as EDIT.
hold(1,function() enc(1,2) end);assert(p.page==3 and shown('lines'))
enc(2,-9);enc(2,1);local direction=params:get('seq3direction');enc(3,1)
assert(params:get('seq3direction')==math.min(4,direction+1))
enc(2,3);tap(3);assert(params:get('seq3muted')==2);tap(3);assert(params:get('seq3muted')==1)
for _=1,12 do enc(2,1) end
hold(1,function() enc(1,1) end);assert(shown('intersections'))
enc(2,-9);enc(3,-9);enc(3,4);assert(params:get('seq3harmonic')==5 and shown('Triad'))
enc(3,1);assert(params:get('seq3harmonic')==6 and shown('Seventh'))
enc(2,9);tap(3)
params:set('seq3modEnabled',2);params:set('seq3lfo1Dest1',2);tap(3)
assert(a.modulation:frozen(3));tap(3);assert(not a.modulation:frozen(3))
pass('Lines and Intersections stay in step with EDIT')

-- Memory: snapshots, clear and undo without a Grid.
hold(1,function() enc(1,1) end);assert(shown('memory'))
params:set('quantize',1)
local stored=snapshotOf(a)
hold(1,function() tap(3) end);assert(a.snapshots[1])
hold(1,function() enc(1,-4) end);enc(1,-9);tap(3);local other=snapshotOf(a);assert(other~=stored)
hold(1,function() enc(1,4) end);tap(3);assert(snapshotOf(a)==stored)
enc(3,1);tap(3);assert(not a.snapshots[2],'K3 never stores over or into a slot')
local output=params:get('seq1output');params:set('seq1output',4)
enc(2,9);tap(3);assert(#a.sequencers==0 and params:get('seq1output')==4)
hold(1,function() enc(1,-3) end);assert(shown('empty'))
hold(1,function() enc(1,3) end);enc(2,-2);tap(3);assert(snapshotOf(a)==stored)
pass('Memory stores, recalls, clears and restores')

-- Save, reload, and doodles with more than four lines.
assert(saveDoodle('panel-test'));p:generate(true);loadDoodle(arg[2]..'/panel-test.doodle')
assert(snapshotOf(a)==stored)
for i=#a.sequencers+1,8 do a.addNewSequence({{x=i,y=1},{x=i,y=2}}) end
assert(saveDoodle('panel-eight'));p:generate(true);assert(#a.sequencers==4)
loadDoodle(arg[2]..'/panel-eight.doodle');assert(#a.sequencers==8)
hold(1,function() enc(1,-9) end);enc(1,20);assert(p.voice==8)
p:generate(true);redraw();assert(#a.sequencers==4)
pass('doodles reload; eight-line doodles stay reachable')

-- General LFO keeps moving a line from its edited place.
params:set('1lfo_target',2);a.moveSequencersPos('x',3,16)
p:setVoice(1);p.all=false
local x=a.sequencers[1].steps[1].x;p:move('x',2)
a.moveSequencersPos('x',4,16)
assert(a.sequencers[1].steps[1].x==(x+2)%16+1,'edit survives the next LFO move')
pass('general LFO follows edits')

-- A Grid plugged in later works at once.
hold(1,function() enc(1,-9) end)
device.device={};local lines=#a.sequencers
params:set('anima_lines',4);redraw();device.key(1,8,1);device.key(1,8,0);gridPage(14);assert(p.page==3);gridPage(13)
device.device=nil
pass('a Grid connected later joins the running script')

-- Random handling must never break the script or the cell counts.
hold(1,function() enc(1,-9) end)
p.setPlaying(true)
for move=1,6000 do
  local r=math.random(12)
  if r<=6 then enc(math.random(3),math.random(-3,3))
  elseif r<=9 then key(math.random(3),math.random(0,1))
  else ticks(math.random(4)) end
  if move%50==0 then
    local counted={}
    for _,seq in ipairs(a.sequencers) do
      assert(#seq.steps==seq.length and seq.index>=1 and seq.index<=seq.length)
      for _,s in ipairs(seq.steps) do local c=(s.y-1)*16+s.x;counted[c]=(counted[c] or 0)+1 end
    end
    for c=1,112 do assert(a.enabled[c]==(counted[c] or 0) and (a.on[c]==0 or a.on[c]==a.enabled[c]),'cell counts') end
  end
end
pass('6000 random gestures leave a consistent figure')
cleanup()
print(count..' panel checks passed')
