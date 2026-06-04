-- binary-rain.lua
-- Binary rain: columns of 0s and 1s, cyberpunk cyan/blue theme
-- Requires: Advanced Monitor connected to computer

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local rnd   = math.random
local floor = math.floor

local function put(x, y, ch, fg, bg)
  if x < 1 or x > W or y < 1 or y > H then return end
  mon.setCursorPos(x, y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  mon.write(ch)
end

local function bit() return tostring(rnd(0, 1)) end

local function newCol(x)
  local len   = rnd(8, floor(H * 0.8))
  local trail = {}
  for i = 1, len do trail[i] = bit() end
  return {
    head  = rnd(1 - len, floor(H * 0.4)),
    len   = len,
    spd   = rnd(1, 2),
    tmr   = rnd(1, 4),
    trail = trail,
  }
end

mon.setBackgroundColor(colors.black)
mon.clear()

local cols = {}
for x = 1, W do cols[x] = newCol(x) end

while true do
  for x = 1, W do
    local c = cols[x]
    c.tmr = c.tmr - 1
    if c.tmr <= 0 then
      c.tmr = c.spd

      put(x, c.head - c.len, " ", colors.black, colors.black)
      c.head = c.head + 1

      -- Flicker trail bits
      if rnd(1, 3) <= 2 then
        local i = rnd(1, c.len)
        c.trail[i] = bit()
      end

      for i = 0, c.len do
        local ty = c.head - i
        if ty >= 1 and ty <= H then
          if i == 0 then
            put(x, ty, bit(), colors.white, colors.black)
          elseif i <= floor(c.len * 0.25) then
            put(x, ty, c.trail[i], colors.cyan, colors.black)
          elseif i <= floor(c.len * 0.6) then
            put(x, ty, c.trail[i], colors.lightBlue, colors.black)
          else
            put(x, ty, c.trail[i], colors.blue, colors.black)
          end
        end
      end

      if c.head - c.len > H then
        cols[x] = newCol(x)
        cols[x].head = rnd(-cols[x].len, -1)
      end
    end
  end
  sleep(0.04)
end
