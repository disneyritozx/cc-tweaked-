-- starfield.lua
-- Stars flying outward from center, warp speed effect
-- Requires: Advanced Monitor connected to computer

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local rnd   = math.random
local floor = math.floor
local sin   = math.sin
local cos   = math.cos
local pi    = math.pi

local function put(x, y, ch, fg, bg)
  if x < 1 or x > W or y < 1 or y > H then return end
  mon.setCursorPos(x, y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  mon.write(ch)
end

local CX = W / 2
local CY = H / 2
local N  = 150

local SYMS = { ".", ".", "+", "*", "O" }
local CORS = { colors.gray, colors.lightGray, colors.lightGray, colors.white, colors.yellow }

local function newStar()
  local angle = rnd() * pi * 2
  return {
    angle = angle,
    dist  = rnd() * math.max(W, H) * 0.5,
    spd   = rnd() * 0.5 + 0.1,
    ox    = floor(CX),
    oy    = floor(CY),
  }
end

mon.setBackgroundColor(colors.black)
mon.clear()

local stars = {}
for i = 1, N do stars[i] = newStar() end

-- Spread initial distances so screen isn't empty at start
for i = 1, N do
  stars[i].dist = rnd() * math.max(W, H) * 0.45
  local s  = stars[i]
  local nx = floor(CX + cos(s.angle) * s.dist)
  local ny = floor(CY + sin(s.angle) * s.dist * 0.5)
  s.ox = nx
  s.oy = ny
end

while true do
  for i = 1, N do
    local s  = stars[i]

    -- Erase old position
    put(s.ox, s.oy, " ", colors.black, colors.black)

    s.dist = s.dist + s.spd

    local nx = floor(CX + cos(s.angle) * s.dist)
    local ny = floor(CY + sin(s.angle) * s.dist * 0.5)

    local pct = math.min(1, s.dist / (math.max(W, H) * 0.48))
    local ci  = math.max(1, math.min(#SYMS, floor(pct * #SYMS) + 1))

    put(nx, ny, SYMS[ci], CORS[ci], colors.black)
    s.ox = nx
    s.oy = ny

    if nx < 1 or nx > W or ny < 1 or ny > H then
      stars[i]      = newStar()
      stars[i].dist = rnd(1, 3)
    end
  end

  sleep(0.03)
end
