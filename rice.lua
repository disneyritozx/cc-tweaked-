-- rice.lua
-- Aesthetic monitor launcher — pick a visual mode from the terminal
-- Modes: matrix-rain, binary-rain, pipes, cava-bars, sl-train, starfield

local mon = peripheral.find("monitor")
if not mon then print("Monitor not found.") return end
mon.setTextScale(0.5)

local W, H  = mon.getSize()
local modo  = "matrix"
local vivo  = true
local rnd   = math.random
local floor = math.floor
local cos   = math.cos
local sin   = math.sin
local pi    = math.pi

-- ─────────────────────────────────────────────
-- UTILS
-- ─────────────────────────────────────────────

local function cls()
  mon.setBackgroundColor(colors.black)
  mon.setTextColor(colors.white)
  mon.clear()
end

local function put(x, y, ch, fg, bg)
  if x < 1 or x > W or y < 1 or y > H then return end
  mon.setCursorPos(x, y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  mon.write(ch)
end

local function puttxt(x, y, txt, fg, bg)
  local tw = select(1, mon.getSize())
  if y < 1 or y > H then return end
  local ex = x + #txt - 1
  if ex < 1 or x > tw then return end
  mon.setCursorPos(math.max(1, x), y)
  if bg then mon.setBackgroundColor(bg) end
  if fg then mon.setTextColor(fg) end
  mon.write(txt:sub(math.max(1,x)-x+1, math.min(tw,ex)-x+1))
end

local function block(x, y, bg)
  put(x, y, " ", colors.black, bg)
end

-- ─────────────────────────────────────────────
-- MATRIX RAIN
-- ─────────────────────────────────────────────

local function modeMatrix()
  W, H = mon.getSize()
  cls()

  local CHARS = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789@#$%*+=|<>?!"
  local NC    = #CHARS
  local function rc() return CHARS:sub(rnd(1,NC), rnd(1,NC)) end

  local function newCol()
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

  local cols = {}
  for x = 1, W do cols[x] = newCol() end

  while modo == "matrix" do
    for x = 1, W do
      local c = cols[x]
      c.tmr = c.tmr - 1
      if c.tmr <= 0 then
        c.tmr = c.spd

        -- Erase tail
        put(x, c.head - c.len, " ", colors.black, colors.black)

        -- Advance head
        c.head = c.head + 1

        -- Flicker a random trail char
        if rnd(1, 2) == 1 then
          c.trail[rnd(1, c.len)] = rc()
        end

        -- Draw full column
        for i = 0, c.len do
          local ty = c.head - i
          if ty >= 1 and ty <= H then
            if i == 0 then
              put(x, ty, rc(), colors.white, colors.black)
            elseif i <= floor(c.len * 0.3) then
              put(x, ty, c.trail[i], colors.lime, colors.black)
            else
              put(x, ty, c.trail[i], colors.green, colors.black)
            end
          end
        end

        if c.head - c.len > H then
          cols[x] = newCol()
          cols[x].head = rnd(-cols[x].len, -1)
        end
      end
    end
    sleep(0.05)
  end
end

-- ─────────────────────────────────────────────
-- BINARY RAIN
-- ─────────────────────────────────────────────

local function modeBinary()
  W, H = mon.getSize()
  cls()

  local function newCol()
    local len   = rnd(8, floor(H * 0.8))
    local trail = {}
    for i = 1, len do trail[i] = tostring(rnd(0,1)) end
    return {
      head  = rnd(1 - len, floor(H * 0.4)),
      len   = len,
      spd   = rnd(1, 2),
      tmr   = rnd(1, 4),
      trail = trail,
    }
  end

  local cols = {}
  for x = 1, W do cols[x] = newCol() end

  while modo == "binary" do
    for x = 1, W do
      local c = cols[x]
      c.tmr = c.tmr - 1
      if c.tmr <= 0 then
        c.tmr = c.spd

        put(x, c.head - c.len, " ", colors.black, colors.black)
        c.head = c.head + 1

        if rnd(1, 2) == 1 then
          c.trail[rnd(1, c.len)] = tostring(rnd(0,1))
        end

        for i = 0, c.len do
          local ty = c.head - i
          if ty >= 1 and ty <= H then
            if i == 0 then
              put(x, ty, tostring(rnd(0,1)), colors.white, colors.black)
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
          cols[x] = newCol()
          cols[x].head = rnd(-cols[x].len, -1)
        end
      end
    end
    sleep(0.04)
  end
end

-- ─────────────────────────────────────────────
-- PIPES
-- ─────────────────────────────────────────────

local function modePipes()
  W, H = mon.getSize()
  cls()

  local DX    = { 1, 0, -1,  0 }
  local DY    = { 0, 1,  0, -1 }
  local PCHAR = { "-", "|", "-", "|" }
  local TURNS = { [1]={2,4}, [2]={1,3}, [3]={2,4}, [4]={1,3} }
  local COLS  = { colors.red, colors.orange, colors.yellow, colors.lime,
                  colors.cyan, colors.lightBlue, colors.blue, colors.purple, colors.magenta }

  local function newPipe()
    return {
      x    = rnd(1, W),
      y    = rnd(1, H),
      dir  = rnd(1, 4),
      col  = COLS[rnd(1, #COLS)],
      life = rnd(floor(W*H/12), floor(W*H/5)),
      turn = rnd(18, 38),
    }
  end

  local pipes = {}
  for i = 1, 5 do pipes[i] = newPipe() end

  local ticks   = 0
  local resetAt = floor(W * H / 3)

  while modo == "pipes" do
    ticks = ticks + 1
    if ticks >= resetAt then
      ticks = 0; cls()
      for i = 1, 5 do pipes[i] = newPipe() end
    end

    for i = 1, #pipes do
      local p  = pipes[i]
      local ch = PCHAR[p.dir]
      if rnd(1, 100) <= p.turn then
        local t = TURNS[p.dir]
        p.dir = t[rnd(1, 2)]
        ch    = "+"
      end
      put(p.x, p.y, ch, p.col, colors.black)
      p.x    = p.x + DX[p.dir]
      p.y    = p.y + DY[p.dir]
      p.life = p.life - 1
      if p.x<1 or p.x>W or p.y<1 or p.y>H or p.life<=0 then
        pipes[i] = newPipe()
      end
    end
    sleep(0.03)
  end
end

-- ─────────────────────────────────────────────
-- CAVA BARS
-- ─────────────────────────────────────────────

local function modeCava()
  W, H = mon.getSize()
  cls()

  local BW    = 2
  local GAP   = 1
  local NBARS = floor(W / (BW + GAP))
  local GRAD  = { colors.blue, colors.cyan, colors.lime, colors.yellow, colors.orange, colors.red }

  local bars = {}
  local tgt  = {}
  for i = 1, NBARS do bars[i] = rnd(1,H); tgt[i] = rnd(1,H) end

  local tick = 0
  while modo == "cava" do
    tick = tick + 1
    if tick % 3 == 0 then
      for i = 1, NBARS do
        if rnd(1,2)==1 then
          local cb  = 1 - math.abs((i/NBARS) - 0.5) * 2
          tgt[i] = rnd(floor(H*0.2), floor(H*(0.5+cb*0.5)))
        end
      end
    end

    for i = 1, NBARS do
      local d = tgt[i] - bars[i]
      bars[i] = bars[i] + (d>0 and math.min(3,d) or d<0 and -1 or 0)
      bars[i] = math.max(1, math.min(H, bars[i]))
    end

    for i = 1, NBARS do
      local bx = (i-1)*(BW+GAP)+1
      local bh = bars[i]
      for y=1, H-bh do for dx=0,BW-1 do block(bx+dx,y,colors.black) end end
      for y=H-bh+1,H do
        local ci = math.max(1,math.min(#GRAD,floor(((H-y)/math.max(1,H-1))*#GRAD)+1))
        for dx=0,BW-1 do block(bx+dx,y,GRAD[ci]) end
      end
      for y=1,H do block(bx+BW,y,colors.black) end
    end
    sleep(0.05)
  end
end

-- ─────────────────────────────────────────────
-- SL TRAIN
-- ─────────────────────────────────────────────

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
  {"( )","( ) "," ( )"},
  {"(o)","(o) "," (o)"},
}
local TH = #LOCO
local TW = 0
for _, l in ipairs(LOCO) do if #l > TW then TW = #l end end

local function modeTrain()
  W, H = mon.getSize()
  cls()
  local ty     = math.max(1, floor((H - TH) / 2) + 1)
  local tx     = W + 2
  local smokes = {}
  local stmr   = 0

  while modo == "train" do
    local erx = tx + TW + 1
    for y = ty, ty+TH-1 do put(erx, y, " ", colors.black, colors.black) end

    for _, s in ipairs(smokes) do
      for i, line in ipairs(s.art) do
        puttxt(s.x, s.y+i-1, string.rep(" ",#line), colors.black, colors.black)
      end
    end

    tx = tx - 1

    for i, line in ipairs(LOCO) do
      puttxt(tx, ty+i-1, line, colors.orange, colors.black)
    end

    stmr = stmr + 1
    if stmr % 5 == 0 then
      table.insert(smokes, {x=tx+28, y=ty-3, art=SMOKE[rnd(1,#SMOKE)]})
    end

    local alive = {}
    for _, s in ipairs(smokes) do
      s.y = s.y - 1
      if s.y >= 1 then
        for i, line in ipairs(s.art) do
          puttxt(s.x, s.y+i-1, line, colors.gray, colors.black)
        end
        table.insert(alive, s)
      end
    end
    smokes = alive

    if tx + TW < 0 then
      tx = W+2; smokes = {}; cls()
    end
    sleep(0.05)
  end
end

-- ─────────────────────────────────────────────
-- STARFIELD
-- ─────────────────────────────────────────────

local function modeStarfield()
  W, H = mon.getSize()
  cls()

  local CX   = W / 2
  local CY   = H / 2
  local N    = 150
  local SYMS = { ".", ".", "+", "*", "O" }
  local CORS = { colors.gray, colors.lightGray, colors.lightGray, colors.white, colors.yellow }

  local function newStar()
    return { angle=rnd()*pi*2, dist=rnd()*math.max(W,H)*0.5, spd=rnd()*0.5+0.1, ox=floor(CX), oy=floor(CY) }
  end

  local stars = {}
  for i = 1, N do
    stars[i] = newStar()
    stars[i].dist = rnd() * math.max(W,H) * 0.45
    local s = stars[i]
    s.ox = floor(CX + cos(s.angle)*s.dist)
    s.oy = floor(CY + sin(s.angle)*s.dist*0.5)
  end

  while modo == "starfield" do
    for i = 1, N do
      local s = stars[i]
      put(s.ox, s.oy, " ", colors.black, colors.black)
      s.dist = s.dist + s.spd
      local nx = floor(CX + cos(s.angle)*s.dist)
      local ny = floor(CY + sin(s.angle)*s.dist*0.5)
      local pct = math.min(1, s.dist/(math.max(W,H)*0.48))
      local ci  = math.max(1, math.min(#SYMS, floor(pct*#SYMS)+1))
      put(nx, ny, SYMS[ci], CORS[ci], colors.black)
      s.ox = nx; s.oy = ny
      if nx<1 or nx>W or ny<1 or ny>H then
        stars[i] = newStar(); stars[i].dist = rnd(1,3)
      end
    end
    sleep(0.03)
  end
end

-- ─────────────────────────────────────────────
-- MODE TABLE
-- ─────────────────────────────────────────────

local MODOS = {
  { id="matrix",   fn=modeMatrix,    nome="Matrix Rain",  desc="Falling chars, green classic" },
  { id="binary",   fn=modeBinary,    nome="Binary Rain",  desc="0s and 1s, cyberpunk blue"    },
  { id="pipes",    fn=modePipes,     nome="Pipes",        desc="Colorful growing pipes"        },
  { id="cava",     fn=modeCava,      nome="CAVA Bars",    desc="Audio visualizer bars"         },
  { id="train",    fn=modeTrain,     nome="SL Train",     desc="Steam locomotive crossing"     },
  { id="starfield",fn=modeStarfield, nome="Starfield",    desc="Warp speed through stars"      },
}

local FN = {}
for _, m in ipairs(MODOS) do FN[m.id] = m.fn end

-- ─────────────────────────────────────────────
-- TERMINAL MENU
-- ─────────────────────────────────────────────

local function termLoop()
  while vivo do
    term.clear()
    term.setCursorPos(1,1)
    print("================================")
    print("       RICE DASHBOARD")
    print("================================")
    for i, m in ipairs(MODOS) do
      local mark = m.id == modo and " >> " or "    "
      print(string.format("%s%d) %-14s%s", mark, i, m.nome, m.desc))
    end
    print("--------------------------------")
    print("    q) Quit")
    print("================================")
    io.write("Choose: ")

    local op = io.read()
    local n  = tonumber(op)
    if op == "q" or op == "Q" then
      vivo = false
    elseif n and MODOS[n] then
      modo = MODOS[n].id
    end
  end
end

-- ─────────────────────────────────────────────
-- ANIMATION LOOP
-- ─────────────────────────────────────────────

local function animLoop()
  while vivo do
    local fn = FN[modo]
    if fn then pcall(fn) end
    sleep(0.05)
  end
  cls()
end

-- ─────────────────────────────────────────────
-- MAIN
-- ─────────────────────────────────────────────

parallel.waitForAny(termLoop, animLoop)
term.clear()
term.setCursorPos(1,1)
print("Rice closed.")
