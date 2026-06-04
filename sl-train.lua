-- sl-train.lua
-- ASCII steam locomotive crossing the screen, SL-style
-- Requires: Advanced Monitor connected to computer

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local rnd   = math.random
local floor = math.floor

local LOCO = {
  "      ====        ________                ___________",
  "  _D _|  |_______/        \\__I_I_____===__|_________|",
  "   |(_)---  |   H\\________/ |   |        =|___ ___|  ",
  "   /     |  |   H  |  |     |   |         ||_| |_||  ",
  "  |      |  |   H  |__--------------------|  |_|    |",
  "  | ________|___H__/__|_____/[][]~\\________|       | ",
  "  |/ |   |-----------I_____I [][] []  D    |=======| ",
  "__/ =| o |=-~~ /~~ /~~ /~~  ____Y___________|/       ",
  " |/-=|___|=    ||   ||   ||  |_____/~\\___/           ",
  "  \\_/      \\__/ \\__/ \\__/ \\__/      \\_/             ",
}

local SMOKE = {
  { "( )", " ( )", "  ( )" },
  { " (o)", "(o) ", " (o)" },
  { "(~)", " (~)", "  (~)" },
}

local function put(x, y, txt, fg, bg)
  local tw = select(1, mon.getSize())
  if y < 1 or y > H then return end
  local ex = x + #txt - 1
  if ex < 1 or x > tw then return end
  mon.setCursorPos(math.max(1, x), y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  local s = math.max(1, x)
  local e = math.min(tw, ex)
  mon.write(txt:sub(s - x + 1, e - x + 1))
end

local function cls()
  mon.setBackgroundColor(colors.black)
  mon.clear()
end

local TH   = #LOCO
local TW   = 0
for _, l in ipairs(LOCO) do if #l > TW then TW = #l end end
local ty   = math.max(1, floor((H - TH) / 2) + 1)

local function run()
  cls()
  local tx     = W + 2
  local smokes = {}
  local stmr   = 0

  while true do
    -- Erase rightmost column of old position
    local erx = tx + TW + 1
    for y = ty, ty + TH - 1 do put(erx, y, " ", colors.black, colors.black) end

    -- Erase old smokes
    for _, s in ipairs(smokes) do
      for i, line in ipairs(s.art) do
        put(s.x, s.y + i - 1, string.rep(" ", #line), colors.black, colors.black)
      end
    end

    tx = tx - 1

    -- Draw locomotive
    for i, line in ipairs(LOCO) do
      put(tx, ty + i - 1, line, colors.orange, colors.black)
    end

    -- Wheels blink
    local wchar = (stmr % 4 < 2) and "o" or "O"
    put(tx + 4,  ty + 9, wchar, colors.white, colors.black)
    put(tx + 45, ty + 9, wchar, colors.white, colors.black)

    -- Spawn smoke
    stmr = stmr + 1
    if stmr % 5 == 0 then
      local sf = SMOKE[rnd(1, #SMOKE)]
      table.insert(smokes, { x = tx + 28, y = ty - 4, art = sf })
    end

    -- Draw + move smokes
    local alive = {}
    for _, s in ipairs(smokes) do
      s.y = s.y - 1
      if s.y >= 1 then
        for i, line in ipairs(s.art) do
          put(s.x, s.y + i - 1, line, colors.gray, colors.black)
        end
        table.insert(alive, s)
      end
    end
    smokes = alive

    -- Reset
    if tx + TW < 0 then
      cls()
      tx     = W + 2
      smokes = {}
    end

    sleep(0.05)
  end
end

run()
