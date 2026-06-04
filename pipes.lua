-- pipes.lua
-- Colorful pipes crawling across the screen, pipes.sh style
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

-- dirs: 1=R 2=D 3=L 4=U
local DX      = { 1, 0, -1,  0 }
local DY      = { 0, 1,  0, -1 }
local PCHAR   = { "-", "|", "-", "|" }
local CORNER  = "+"
-- which dirs can be turned to from current dir (no going backward)
local TURNS   = { [1]={2,4}, [2]={1,3}, [3]={2,4}, [4]={1,3} }

local COLORS  = {
  colors.red, colors.orange, colors.yellow, colors.lime,
  colors.cyan, colors.lightBlue, colors.blue, colors.purple, colors.magenta,
}

local MAX_PIPES = 5

local function newPipe()
  return {
    x     = rnd(1, W),
    y     = rnd(1, H),
    dir   = rnd(1, 4),
    color = COLORS[rnd(1, #COLORS)],
    life  = rnd(floor(W*H/12), floor(W*H/5)),
    turn  = rnd(18, 38),
  }
end

mon.setBackgroundColor(colors.black)
mon.clear()

local pipes = {}
for i = 1, MAX_PIPES do pipes[i] = newPipe() end

local ticks    = 0
local resetAt  = floor(W * H / 3)

while true do
  ticks = ticks + 1

  if ticks >= resetAt then
    ticks = 0
    mon.setBackgroundColor(colors.black)
    mon.clear()
    for i = 1, MAX_PIPES do pipes[i] = newPipe() end
  end

  for i = 1, MAX_PIPES do
    local p  = pipes[i]
    local ch = PCHAR[p.dir]

    if rnd(1, 100) <= p.turn then
      local t = TURNS[p.dir]
      p.dir = t[rnd(1, 2)]
      ch    = CORNER
    end

    put(p.x, p.y, ch, p.color, colors.black)

    p.x    = p.x + DX[p.dir]
    p.y    = p.y + DY[p.dir]
    p.life = p.life - 1

    if p.x < 1 or p.x > W or p.y < 1 or p.y > H or p.life <= 0 then
      pipes[i] = newPipe()
    end
  end

  sleep(0.03)
end
