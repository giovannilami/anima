-- The norns pages, keys and encoders. They are the same with and without a
-- Grid; pads and screen show one shared page and one shared voice.
-- The gestures follow debito: K1+E1 changes page, E1 chooses the voice,
-- K2 and K3 act on release after a short tap and modify the encoders when held.
local C = include('anima/lib/constants')
local Settings = include('anima/lib/track_settings')
local Figure = include('anima/lib/figure')
local W,H = C.CANVAS_LENGTH,C.CANVAS_HEIGHT
local P = {}; P.__index = P

P.VOICES = 4       -- generated lines, and lines without a Grid
P.GRID_VOICES = 8
P.TAP_SECONDS = 0.5
P.TICKS_PER_BEAT = 8
P.pages = {'canvas','material','lines','intersections','memory'}
P.CANVAS,P.MATERIAL,P.LINES,P.INTERSECTIONS,P.MEMORY = 1,2,3,4,5
P.memoryFields = {'Snapshot','Undo','Redo','Clear'}
-- Material and Memory have no pads of their own: Canvas stays under the hand.
local views = {C.PAGE_CANVAS,C.PAGE_CANVAS,C.PAGE_LINES,C.PAGE_INTERSECTIONS,C.PAGE_CANVAS}
local pageOfView = {P.CANVAS,P.LINES,P.INTERSECTIONS}
local MIXED_RATES = {2,2,3,3,4,5}
local clamp = util.clamp

function P.new(animator,options)
  return setmetatable({animator=animator,setPlaying=options.setPlaying,isPlaying=options.isPlaying,
    hasGrid=options.hasGrid,background=options.background,    time=options.time or util.time,later=options.later,
    page=1,voice=1,all=true,step=1,field={[3]=1,[4]=1,[5]=1},snapshot=1,
    k1=false,down={},tick=0,pending={},meetings={},lineMeetings={}},P)
end

P.MARK_TIME=0.45 -- seconds a meeting stays visible on Canvas
function P.addParams(animator)
  params:add_group('GENERATE','GENERATE',16)
  params:add_trigger('anima_generate','generate figure')
  params:set_action('anima_generate',function() if animator.panel then animator.panel:generate(true) end end)
  params:add_number('anima_lines','lines',1,P.VOICES,P.VOICES)
  params:add_number('anima_meetings','meetings per bar',0,5,2)
  params:add_number('anima_shortest','shortest line',2,W,3)
  params:add_number('anima_longest','longest line',2,W,12)
  params:add_option('anima_rates','rates',{'keep','all x1','mixed'},3)
  params:add_option('anima_actions','intersections',{'keep','harmony','harmony + rhythm'},2)
  for i=1,P.GRID_VOICES do params:add_number('anima_hits'..i,'hits V'..i,0,W,5) end
  params:add_trigger('anima_undo','undo')
  params:set_action('anima_undo',function() if animator.panel then animator.panel:travel(false) end end)
end

-- One page for screen and pads.
function P:setPage(page)
  self.page=clamp(page,1,#P.pages)
  self.animator.grid:showView(views[self.page])
end
function P:onView(view) self.page=pageOfView[view];self.down={} end
-- A pad pressed on the drawing brings Material to that line and step.
function P:onCell(x,y)
  if self.page~=P.MATERIAL then return end
  local first=self.voice
  for offset=0,#self.animator.sequencers-1 do
    local voice=(first-1+offset)%#self.animator.sequencers+1
    for i,s in ipairs(self:sequence(voice).steps) do
      if s.x==x and s.y==y then self:setVoice(voice);self.step=i;return end
    end
  end
end

function P:message(value)
  self.status,self.statusUntil=value,self.time()+1.2
  if self.later then self.later(1.25,self.animator.redraw) end
end
function P:currentStatus()
  if self.status and self.time()<self.statusUntil then return self.status end
end

function P:sequence(i) return self.animator.sequencers[i or self.voice] end
-- Lines already there stay reachable, whatever the number.
function P:lastVoice()
  local count=#self.animator.sequencers
  return math.max(count,math.min(self.hasGrid() and P.GRID_VOICES or P.VOICES,count+1))
end
function P:setVoice(i)
  self.voice=clamp(i,1,self:lastVoice())
  self.animator.grid.selected=self.voice
  local seq=self:sequence()
  self.step=clamp(self.step,1,seq and seq.length or 1)
end

-- A recalled scene or a loaded doodle can hold fewer lines or shorter ones.
function P:refresh()
  -- Pads can choose a voice too.
  if self.animator.grid.selected~=self.voice then self:setVoice(self.animator.grid.selected) end
  local seq=self:sequence()
  if self.voice>self:lastVoice() or self.step>(seq and seq.length or 1) then self:setVoice(self.voice) end
end

function P:edit(key,fn,window)
  self.animator.history:perform('panel-'..key,function() self.animator.withUpdate(fn) end,window or 0.35)
end

function P:set(key,value,voice) params:set(Settings.id(voice or self.voice,key),value) end

-- Chance and ratchet have a switch and a value, on the pads as here: turning
-- sets the value and switches on, K3 only switches.
function P:changeSwitched(key,d,low,high)
  self:set(key,clamp(self:sequence()[key]+d,low,high))
  self:set(key..'Enabled',2)
end
local function switched(key,label,low,high,suffix)
  return {key=key,label=label,
    format=function(value,seq)
      local state=seq[key..'Enabled'] and '' or (key=='ratchet' and seq.rhythm==3 and ' int' or ' off')
      return value..(suffix or '')..state
    end,
    change=function(self,seq,d) self:changeSwitched(key,d,low,high) end,
    press=function(self,seq) self:set(key..'Enabled',seq[key..'Enabled'] and 1 or 2) end}
end
local function option(key,label,names)
  return {key=key,label=label,format=function(value) return names[value] end,
    change=function(self,seq,d) self:set(key,clamp(seq[key]+d,1,#names)) end}
end
local function switch(key,label)
  return {key=key,label=label,format=function(value) return value and 'on' or 'off' end,
    change=function(self,seq,d) self:set(key,d>0 and 2 or 1) end,
    press=function(self,seq) self:set(key,seq[key] and 1 or 2) end}
end
local function number(key,label,low,high,scale,suffix)
  return {key=key,label=label,format=function(value) return value..(suffix or '') end,
    change=function(self,seq,d) self:set(key,clamp(seq[key]+d*(scale or 1),low,high)) end}
end
local rate=option('rate','Rate',C.RATE_LABELS)
local direction=option('direction','Direction',C.DIRECTIONS)
local chance=switched('probability','Chance',0,100,'%')
local ratchet=switched('ratchet','Ratchet',0,4)
local mute,solo=switch('muted','Mute'),switch('solo','Solo')
local octave={key='octave',label='Octave',format=function(value) return string.format('%+d',value) end,change=function() end}
local transpose=number('transpose','Transpose',-48,48)
local velocity=number('velocity','Velocity',1,127)
local length=number('duration','Note length',5,4000,5,' ms')
local output=option('output','Output',Settings.routeNames)
local nbVoice={label='n.b. voice',
  read=function(seq,self) return params:string(Settings.id(self.voice,'nb')) end,
  change=function(self,seq,d) params:delta(Settings.id(self.voice,'nb'),d) end}

-- What the next step will use, with its source when that is not the base.
function P:value(field,seq)
  if field.read then return field.read(seq,self) end
  local mod=self.animator.modulation
  if mod and mod:mapped(seq,field.key) then
    local live=mod:preview(seq,self.voice)[field.key]
    return (mod:frozen(self.voice,field.key) and 'HOLD ' or 'LFO ')..field.format(live,seq)
  end
  return field.format(seq[field.key],seq)
end
local harmony=option('harmonic','Harmony',C.HARMONIC_ACTIONS)
local triad=option('triadType','Triad',C.TRIAD_TYPES)
local seventh=option('seventhType','Seventh',C.SEVENTH_TYPES)
local rhythm=option('rhythm','Rhythm',C.RHYTHM_ACTIONS)
local lfo=switch('modEnabled','LFO')
local freeze={label='LFO hold',read=function(seq,self)
    local mod=self.animator.modulation
    local held,mapped=mod:holdCounts(seq,self.voice)
    return mapped==0 and 'no targets' or held..'/'..mapped
  end,
  change=function() end,
  press=function(self,seq) self.animator.modulation:freeze(seq,self.voice) end}
function P:fields()
  local seq=self:sequence()
  if self.page==P.LINES then
    local list={rate,direction,chance,ratchet,mute,solo,transpose,velocity,length,output}
    if seq and self.animator.modulation:mapped(seq,'octave') then table.insert(list,7,octave) end
    if seq and (seq.output==3 or seq.output==9) then list[#list+1]=nbVoice end
    return list
  end
  if seq and seq.harmonic==5 then return {harmony,triad,rhythm,lfo,freeze} end
  if seq and seq.harmonic==6 then return {harmony,seventh,rhythm,lfo,freeze} end
  return {harmony,rhythm,lfo,freeze}
end

-- Shape edits ---------------------------------------------------------------
function P:reshape(key,change)
  local seq=self:sequence();if not seq then return end
  local line=Figure.read(seq.steps)
  local before=line.x..':'..line.y..':'..line.angle..':'..line.length
  change(line)
  if before==line.x..':'..line.y..':'..line.angle..':'..line.length then return end
  self:edit(key..self.voice,function() self.animator.reshape(self.voice,Figure.steps(line)) end)
  self.step=clamp(self.step,1,seq.length)
end
function P:move(axis,d)
  if self.all and self.page==P.CANVAS then
    self:edit('move-all-'..axis,function() self.animator.moveSequencers(axis,d,axis=='x' and W or H) end)
  else
    self:reshape('move-'..axis,function(line)
      line[axis]=(line[axis]+d-1)%(axis=='x' and W or H)+1
    end)
  end
end
function P:changeLength(d)
  self:reshape('length',function(line) line.length=clamp(line.length+d,Figure.MIN_LENGTH,Figure.maxLength(line.angle)) end)
end
function P:turn(d)
  self:reshape('angle',function(line)
    line.angle=(line.angle+d-1)%#Figure.angles+1
    line.length=math.min(line.length,Figure.maxLength(line.angle))
  end)
end
function P:toggleStep(voice,step)
  local a=self.animator
  local seq=a.sequencers[voice]
  local place=seq and seq.steps[step];if not place then return end
  self:edit('step',function()
    a.syncMasks()
    local lit=not (a.on[Figure.cell(place)]>0)
    -- The cell belongs to every line that crosses it, exactly as on the Grid.
    for _,other in ipairs(a.sequencers) do
      for i,s in ipairs(other.steps) do if s.x==place.x and s.y==place.y then other.mask[i]=lit end end
    end
    a.rebuildCells()
  end,0)
end

-- Generation ----------------------------------------------------------------
local harmonies,rhythms={1,2,2,3,4,4,5},{1,1,1,2,3,4,5}
function P:generate(whole)
  local a=self.animator
  if a.closing then return end
  local voice=self.voice
  local mode=params:get('anima_rates')
  local function track(i)
    local seq=a.sequencers[i]
    local rate=seq and seq.rate or params:get(Settings.id(i,'rate'))
    -- A single new line keeps its own speed; a new figure can roll them all.
    local rates=(not whole or mode==1) and {rate} or mode==2 and {C.RATE_DEFAULT} or MIXED_RATES
    return {hits=params:get('anima_hits'..i),rates=rates,
      direction=params:get(Settings.id(i,'direction'))}
  end
  local options={goal=params:get('anima_meetings'),shortest=params:get('anima_shortest'),
    longest=math.max(params:get('anima_shortest'),params:get('anima_longest'))}
  local tracks,fixed,lit={},{},{}
  if whole then
    for i=1,params:get('anima_lines') do tracks[i]=track(i) end
  else
    voice=math.min(voice,#a.sequencers+1)
    tracks[1]=track(voice)
    fixed,lit=a.forecastLines(voice)
    -- The new line enters on a coming beat: look at the others as they will be.
    for _,line in ipairs(fixed) do self.advance(line,self:ticksToBeat()) end
  end
  local due=self.tick+self:ticksToBeat()+1
  local figure=whole and 'figure' or 'V'..voice
  local actions=whole and params:get('anima_actions') or 1
  local function enter(result)
    self:edit('generate',function()
      a.place(result,whole and 1 or voice,whole)
      if actions>1 then
        for i=1,#result do
          self:set('harmonic',harmonies[math.random(#harmonies)],i)
          if actions==3 then self:set('rhythm',rhythms[math.random(#rhythms)],i) end
        end
      end
    end,0)
    self:setVoice(self.voice)
  end
  self:cancel()
  if self.isPlaying() and self.background then
    -- Searching takes longer than a tick on norns, so it leaves room between
    -- attempts; a newer request or an undo makes this one obsolete.
    local request=self.request
    self.searching=true
    self:message(figure..' next beat')
    self.background(function(pause)
      options.pause=function() pause();if request~=self.request then error('superseded',0) end end
      local ok,result=pcall(Figure.generate,tracks,options,fixed,lit)
      if request~=self.request then return end
      self.searching=false
      if not ok then print('anima generate: '..tostring(result));return end
      if not a.closing then self:atBeat('generate',function() enter(result) end,due) end
    end)
  else
    enter(Figure.generate(tracks,options,fixed,lit))
    self:message(figure..' generated')
  end
  a.redraw()
end

-- Silent ticks left before the beat that receives new material. A beat that is
-- too close to finish the search in time gives way to the following one.
function P:ticksToBeat()
  if not self.isPlaying() then return 0 end
  local wait=P.TICKS_PER_BEAT-1-self.tick%P.TICKS_PER_BEAT
  return wait<3 and wait+P.TICKS_PER_BEAT or wait
end

-- Move a forecast line `ticks` ahead without playing it.
function P.advance(line,ticks)
  for _=1,ticks do
    line.count=line.count%line.div+1
    if line.count==1 then
      local seq={index=line.index,length=#line.cells,directionStep=line.directionStep}
      if line.direction==C.DIRECTION_REVERSE then seq.index=(seq.index-2)%seq.length+1
      elseif line.direction==C.DIRECTION_PENDULUM then
        local nextIndex=seq.index+seq.directionStep
        if nextIndex>seq.length or nextIndex<1 then
          seq.directionStep=-seq.directionStep;nextIndex=seq.index+seq.directionStep
        end
        seq.index=nextIndex
      elseif line.direction==C.DIRECTION_FORWARD then seq.index=seq.index%seq.length+1 end
      line.index,line.directionStep=line.reset and 1 or seq.index,seq.directionStep
      line.reset=false
    end
  end
end

-- Structural changes enter together on the beat; at rest they apply at once.
function P:atBeat(name,fn,due)
  if self.isPlaying() then self.pending[name]={fn=fn,due=due or 0} else fn() end
end
function P:cancel()
  self.request=(self.request or 0)+1
  self.searching=false
  self.pending={}
end
function P:waiting() return self.searching or next(self.pending)~=nil end
function P:onTick(tick)
  self.tick=tick
  if tick%P.TICKS_PER_BEAT~=0 then return end
  for _,name in ipairs({'generate','align'}) do
    local pending=self.pending[name]
    if pending and tick>=pending.due then self.pending[name]=nil;pending.fn() end
  end
end
function P:align(voice)
  self:atBeat('align',function() self.animator.align(voice) end)
end

function P:onMeeting(position,seqs)
  local now=self.time()
  self.meetings[position]=now
  for _,seq in ipairs(seqs) do self.lineMeetings[seq.editId]=now end
end

-- Recomputed only when something that affects it has changed.
function P:forecast()
  local a,parts=self.animator,{}
  for i,seq in ipairs(a.sequencers) do
    local line=Figure.read(seq.steps)
    parts[#parts+1]=table.concat({seq.editId,line.x,line.y,line.angle,line.length,seq.rate,seq.direction},',')
    for _,s in ipairs(seq.steps) do parts[#parts+1]=a.on[Figure.cell(s)]>0 and '1' or '0' end
  end
  local signature=table.concat(parts)
  if signature~=self.signature then
    self.signature=signature
    self.meetingsPerBar=#a.sequencers>1 and Figure.forecast(a.forecastLines()) or 0
  end
  return self.meetingsPerBar
end

function P:travel(redo)
  self:cancel()
  local ok=self.animator.history:travel(redo)
  if ok then self:setVoice(self.animator.grid.selected) end
  self:message(ok and (redo and 'redo' or 'undo') or 'nothing to '..(redo and 'redo' or 'undo'))
  self.animator.redraw()
end

-- Controls ------------------------------------------------------------------
function P:enc(n,d)
  local a=self.animator
  for _,held in pairs(self.down) do held.used=true end
  if self.k1 and n==1 then
    self:setPage(self.page+d)
    self:setVoice(self.voice)
    a.redraw();return
  end
  if a.grid.previewKey then
    -- Column 15 held: the encoders work on the line being shown.
    if n==1 then self:setVoice(self.voice+d)
    else self:reshape('move-'..n,function(line)
      local axis,size=n==2 and 'y' or 'x',n==2 and H or W
      line[axis]=(line[axis]+d-1)%size+1
    end) end
  elseif n==1 and self.page==P.CANVAS then
    local position=clamp((self.all and 0 or self.voice)+d,0,self:lastVoice())
    self.all=position==0
    if position>0 then self:setVoice(position) end
  elseif n==1 then self.all=false;self:setVoice(self.voice+d)
  elseif self.page==P.CANVAS then
    if self.k1 then params:delta(n==2 and 'anima_meetings' or 'anima_lines',d)
    else self:move(n==2 and 'y' or 'x',d) end
  elseif self.page==P.MATERIAL then self:materialEnc(n,d)
  elseif self.page==P.MEMORY then
    if n==2 then self.field[5]=clamp(self.field[5]+d,1,#P.memoryFields)
    elseif self.field[5]==1 then self.snapshot=clamp(self.snapshot+d,1,8) end
  else
    local fields=self:fields()
    self.field[self.page]=clamp(self.field[self.page],1,#fields)
    if n==2 then self.field[self.page]=clamp(self.field[self.page]+d,1,#fields)
    elseif self:sequence() then fields[self.field[self.page]].change(self,self:sequence(),d) end
  end
  a.redraw()
end

function P:materialEnc(n,d)
  local seq=self:sequence();if not seq then return end
  if self.k1 then
    if n==2 then self:changeLength(d) else self:move('y',-d) end
  elseif self.down[2] then
    if n==2 then self:set('rate',clamp(seq.rate+d,1,#C.RATE_LABELS))
    else params:delta('anima_hits'..self.voice,d) end
  elseif self.down[3] then
    if n==2 then self:changeSwitched('probability',d,0,100) else self:turn(d>0 and 1 or -1) end
  elseif n==2 then self.step=clamp(self.step+d,1,seq.length)
  else self:move('x',d) end
end

function P:key(n,z)
  local a=self.animator
  if n==1 then self.k1=z==1;a.redraw();return end
  if z==1 then
    if self.k1 then
      if n==2 then self:toggleTransport()
      elseif self.page==P.MEMORY then self:storeSnapshot()
      else self:travel(false) end
      return
    end
    self.down[n]={time=self.time(),used=false,voice=self.voice,step=self.step,page=self.page}
    a.redraw();return
  end
  local held=self.down[n];self.down[n]=nil
  if held and not held.used and self.time()-held.time<P.TAP_SECONDS then self:tap(n,held) end
  a.redraw()
end

function P:tap(n,held)
  if held.page==P.MATERIAL then
    if n==3 then self:generate(false) else self:toggleStep(held.voice,held.step) end
  elseif n==2 then
    self:align(not (self.all and self.page==P.CANVAS) and self.voice or nil)
    self:message(self.isPlaying() and 'reset next beat' or 'reset')
  elseif held.page==P.CANVAS then self:generate(self.all)
  elseif held.page==P.MEMORY then self:memoryAction()
  else
    local field=self:fields()[self.field[held.page]]
    if field and field.press and self:sequence() then field.press(self,self:sequence()) end
  end
end

function P:toggleTransport()
  local playing=not self.isPlaying()
  self.setPlaying(playing)
  self:message(playing and 'play' or 'stop')
  self.animator.redraw()
end

function P:storeSnapshot()
  if self.field[5]~=1 then return end
  self.animator.grid:event{i=self.snapshot,isClearHeld=true,type=C.EVENT_SNAPSHOT}
  self:message('snapshot '..self.snapshot..' stored')
  self.animator.redraw()
end
function P:memoryAction()
  local a,field=self.animator,self.field[5]
  if field==1 then
    if a.snapshots[self.snapshot] then
      self:cancel()
      a.grid:event{i=self.snapshot,isClearHeld=false,type=C.EVENT_SNAPSHOT}
      self:message('snapshot '..self.snapshot)
    else self:message('empty: K1+K3 stores') end
  elseif field==4 then
    self:cancel()
    self:edit('clear',function()
      if a.outputs then a.outputs:panic() end
      -- Lines go, track settings and stored snapshots stay.
      a.place({},1,true)
    end,0)
    self:setVoice(1);self:message('cleared: undo restores')
  else self:travel(field==3) end
end
return P
