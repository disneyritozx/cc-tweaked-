-- cava-bars.lua
-- Animated audio visualizer bars (cava-style), blue to red gradient
-- Requires: Advanced Monitor connected to computer

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local rnd   = math.random
local floor = math.floor

local function block(x, y, bg)
  if x < 1 or x > W or y < 1 or y > H then return end
  mon.setCursorPos(x, y)
  mon.setBackgroundColor(bg)
  mon.write(" ")
end

local GAP   = 1
local BW    = 2
local NBARS = floor(W / (BW + GAP))
local GRAD  = {
  colors.blue, colors.cyan, colors.lime,
  colors.yellow, colors.orange, colors.red,
}

local bars = {}
local targets = {}
for i = 1, NBARS do
  bars[i]    = rnd(1, H)
  targets[i] = rnd(1, H)
end

mon.setBackgroundColor(colors.black)
mon.clear()

local tick = 0

while true do
  tick = tick + 1

  -- Update targets periodically with varying rhythm
  if tick % 3 == 0 then
    for i = 1, NBARS do
      if rnd(1, 2) == 1 then
        -- Simulate bass/treble: center bars tend higher
        local center_bias = 1 - math.abs((i / NBARS) - 0.5) * 2
        local base        = floor(H * 0.2)
        local peak        = floor(H * (0.5 + center_bias * 0.5))
        targets[i] = rnd(base, peak)
      end
    end
  end

  -- Smooth movement toward target (faster up, slower down = natural decay)
  for i = 1, NBARS do
    local diff = targets[i] - bars[i]
    if diff > 0 then
      bars[i] = bars[i] + math.min(3, diff)
    elseif diff < 0 then
      bars[i] = bars[i] - 1
    end
    bars[i] = math.max(1, math.min(H, bars[i]))
  end

  -- Draw bars
  for i = 1, NBARS do
    local bx = (i - 1) * (BW + GAP) + 1
    local bh = bars[i]

    -- Empty space above
    for y = 1, H - bh do
      for dx = 0, BW - 1 do block(bx + dx, y, colors.black) end
    end

    -- Colored bar (gradient bottom=red to top=blue)
    for y = H - bh + 1, H do
      local pct = (H - y) / math.max(1, H - 1)
      local ci  = math.max(1, math.min(#GRAD, floor(pct * #GRAD) + 1))
      for dx = 0, BW - 1 do block(bx + dx, y, GRAD[ci]) end
    end

    -- Gap column
    for y = 1, H do block(bx + BW, y, colors.black) end
  end

  sleep(0.05)
end
