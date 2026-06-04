-- matrix-rain.lua
-- Classic Matrix rain: proper falling columns with stored trails
-- Requires: Advanced Monitor connected to computer

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local rnd   = math.random
local floor = math.floor

local CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$%*+=|<>?!"
local NC    = #CHARS
local function rc() return CHARS:sub(rnd(1,NC), rnd(1,NC)) end

local function put(x, y, ch, fg, bg)
  if x < 1 or x > W or y < 1 or y > H then return end
  mon.setCursorPos(x, y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  mon.write(ch)
end

-- Each column: head falls downward, trail stays above
local function newCol(x)
  local len   = rnd(6, floor(H * 0.65))
  local trail = {}
  for i = 1, len do trail[i] = rc() end
  return {
    head  = rnd(1 - len, floor(H * 0.5)),
    len   = len,
    spd   = rnd(1, 3),
    tmr   = rnd(1, 6),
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

      -- Erase position that just left the trail
      put(x, c.head - c.len, " ", colors.black, colors.black)

      -- Move head down
      c.head = c.head + 1

      -- Flicker 1-2 random chars in the existing trail
      if rnd(1, 2) == 1 then
        local i  = rnd(1, c.len)
        c.trail[i] = rc()
      end

      -- Draw full column from head up to trail top
      for i = 0, c.len do
        local ty = c.head - i
        if ty >= 1 and ty <= H then
          if i == 0 then
            -- Head: bright white
            put(x, ty, rc(), colors.white, colors.black)
          elseif i <= floor(c.len * 0.3) then
            -- Hot trail: lime green
            put(x, ty, c.trail[i], colors.lime, colors.black)
          else
            -- Fading trail: dark green
            put(x, ty, c.trail[i], colors.green, colors.black)
          end
        end
      end

      -- Reset when completely below screen
      if c.head - c.len > H then
        cols[x] = newCol(x)
        -- Gap before restarting: start above the screen
        cols[x].head = rnd(-cols[x].len, -1)
      end
    end
  end
  sleep(0.05)
end
