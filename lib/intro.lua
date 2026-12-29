local Intro = {}
Intro.__index = Intro

local width, height = 128, 64
local record_size = 1 + width * height

-- Each frame starts with its duration in centiseconds, followed by OLED levels.
function Intro.load(path)
  local file = io.open(path, "rb")
  if not file then return nil end
  local data = file:read("*a")
  file:close()
  if not data or #data == 0 or #data % record_size ~= 0 then return nil end

  local ends = {}
  local duration = 0
  for offset = 1, #data, record_size do
    local delay = data:byte(offset)
    if delay == 0 then return nil end
    duration = duration + delay
    ends[#ends + 1] = duration
  end
  return setmetatable({data=data, ends=ends, frame=1}, Intro)
end

function Intro:draw(elapsed)
  local centiseconds = elapsed * 100
  while self.ends[self.frame] and centiseconds >= self.ends[self.frame] do
    self.frame = self.frame + 1
  end
  if not self.ends[self.frame] then return false end
  local offset = (self.frame - 1) * record_size + 1
  screen.poke(0, 0, width, height, self.data:sub(offset + 1, offset + record_size - 1))
  screen.update()
  return true
end

return Intro
