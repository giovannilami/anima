-- Opening clip. Usage: lua tests/intro.lua /path/to/norns /writable/data
-- Reuses the device simulations of tests/runtime.lua, up to script loading.
local source=assert(io.open('tests/runtime.lua')):read('*a')
local cut=assert(source:find("dofile('anima.lua')",1,true))
local prelude=source:sub(1,cut-1)
local file=assert(io.open('assets/intro.frames','rb'));local data=file:read('*a');file:close()
local record=1+128*64
assert(#data%record==0,'complete frames')
local total=0
for offset=1,#data,record do
  assert(data:byte(offset)>0,'frame duration')
  total=total+data:byte(offset)/100
  assert(not data:sub(offset+1,offset+record-1):find('[^%z\1-\15]'),'OLED levels 0-15')
end
assert(total<3,'clip under three seconds')
print('PASS intro clip has complete 128x64 frames and lasts '..total..' s')

local function start(codePath)
  local env=setmetatable({arg=arg},{__index=_G});env._G=env
  assert(load(prelude..[[
    now=100;util.time=function() return now end
    pokes={};updates=0
    screen.poke=function(x,y,w,h,s) assert(x==0 and y==0 and w==128 and h==64 and #s==8192);pokes[#pokes+1]=s end
    slept={};cancelled={}
    clock.sleep=function(t) slept[#slept+1]=t;coroutine.yield() end
    local cancel=clock.cancel
    clock.cancel=function(id) cancelled[id]=true;cancel(id) end
    allTasks=tasks;device=gridDevice
    texts=function() return screenTexts end
    clearTexts=function() screenTexts={} end
  ]]..'\n_path=...;',"@runtime prelude",'t',_G))({code=codePath})
  dofile('anima.lua');init()
end
local function frameAt(t)
  local ends=0
  for offset=1,#data,record do
    ends=ends+data:byte(offset)
    if t*100<ends then return data:sub(offset+1,offset+record-1) end
  end
end
local function introTask() return allTasks[3] end
local function step() assert(coroutine.resume(introTask())) end
local function interfaceShown()
  for _,value in ipairs(texts()) do if value=='anima / CANVAS' then return true end end
  return false
end
os.execute('mkdir -p "'..arg[2]..'/code/anima/assets"')
local copy=assert(io.open(arg[2]..'/code/anima/assets/intro.frames','wb'));copy:write(data);copy:close()
local code=arg[2]..'/code/'
local case=arg[3]
if case=='play' then
  start(code)
  assert(#pokes>0 and pokes[#pokes]==frameAt(0) and not interfaceShown(),'first frame on load')
  for _,t in ipairs({0.505,1.305,2.045,2.605}) do
    now=100+t;step();assert(pokes[#pokes]==frameAt(t),'frame follows elapsed time')
  end
  now=100+total+0.01;local count=#pokes;step()
  assert(#pokes==count and interfaceShown(),'interface follows the clip')
  assert(coroutine.status(introTask())=='dead','drawing task ends')
  print('PASS intro follows time and hands over to Canvas')
elseif case=='skip' then
  for _,control in ipairs({'key','enc','grid'}) do
    start(code);now=100.4;step();assert(not interfaceShown())
    if control=='key' then key(2,1)
    elseif control=='enc' then enc(3,1)
    else device.key(1,1,1);device.key(4,1,1);device.key(4,1,0);device.key(1,1,0) end
    redraw();assert(interfaceShown(),control..' skips the clip')
    if control=='grid' then
      local hint=false
      for _,value in ipairs(texts()) do if value=='Hold 2 pads to draw' then hint=true end end
      assert(not hint,'the skipping gesture still draws its line')
    end
    local count=#pokes;step();assert(#pokes==count and coroutine.status(introTask())=='dead')
    cleanup()
  end
  print('PASS key, encoder and Grid skip the intro and keep their action')
elseif case=='menu' then
  start(code);local script=redraw;redraw=function() end
  local count=#pokes;now=101;step();assert(#pokes==count,'silent behind the norns menu')
  now=100+total+1;step();assert(coroutine.status(introTask())=='dead')
  redraw=script;redraw();assert(interfaceShown() and #pokes==count)
  print('PASS intro ends on time behind the norns menu')
elseif case=='missing' then
  start(arg[2]..'/nowhere/');assert(#pokes==0 and interfaceShown() and not introTask())
  print('PASS missing clip opens Canvas directly')
elseif case=='cleanup' then
  start(code);cleanup();assert(cancelled[3],'drawing task cancelled')
  local count=#pokes;redraw();assert(#pokes==count)
  print('PASS cleanup during the intro stops it')
end
