local here = arg and arg[0] or "tests/test_layout.lua"
local t = dofile((here:match("^(.*)[/\\]") or ".") .. "/helper.lua").new(here)

local BZ = t.load({ "Config.lua", "Tokens.lua", "Values.lua", "Parser.lua", "Layout.lua" })
local L = BZ.Layout

local function compute(classes, sizes)
  return L.Compute(BZ.Parser.Parse(classes).base, sizes)
end
local function pos(r)
  local out = {}
  for i, it in ipairs(r.items) do out[i] = string.format("%g,%g,%g,%g", it.x, it.y, it.w, it.h) end
  return table.concat(out, " ")
end
local function size(r) return r.width .. "x" .. r.height end

local A, B, C = { 10, 20 }, { 30, 40 }, { 50, 10 }

-- row with gap; the container fits its content
local r = compute("flex gap-2", { A, B })
t.assert_eq(pos(r), "0,0,10,20 18,0,30,40", "row with gap-2 (8px)")
t.assert_eq(size(r), "48x40", "auto size = 10+8+30 wide, tallest item high")

-- column
r = compute("flex flex-col gap-1", { A, B })
t.assert_eq(pos(r), "0,0,10,20 0,24,30,40", "column with gap-1 (4px)")
t.assert_eq(size(r), "30x64", "column auto size")

-- padding offsets everything and grows the auto size
r = compute("flex p-2", { A })
t.assert_eq(pos(r), "8,8,10,20", "padding offsets the first item")
t.assert_eq(size(r), "26x36", "padding is added to the auto size")
t.assert_eq(pos(compute("flex pl-4 pt-1", { A })), "16,4,10,20", "per-side padding")

-- explicit size wins over content size
t.assert_eq(size(compute("flex w-32 h-16", { A })), "128x64", "explicit container size")

-- justify on the main axis: container 100 wide (w-25), A+B = 40, free = 60
t.assert_eq(pos(compute("flex w-25", { A, B })), "0,0,10,20 10,0,30,40", "justify defaults to start")
t.assert_eq(pos(compute("flex justify-center w-25", { A, B })), "30,0,10,20 40,0,30,40", "justify-center")
t.assert_eq(pos(compute("flex justify-end w-25", { A, B })), "60,0,10,20 70,0,30,40", "justify-end")
-- between: A+B+C = 90, free 10, two gaps => 5 each
t.assert_eq(pos(compute("flex justify-between w-25", { A, B, C })), "0,0,10,20 15,0,30,40 50,0,50,10", "justify-between")
-- between with a single item behaves like start
t.assert_eq(pos(compute("flex justify-between w-25", { A })), "0,0,10,20", "justify-between with one item")
-- between never goes below the gap when content overflows
t.assert_eq(pos(compute("flex justify-between gap-1 w-10", { A, B })), "0,0,10,20 14,0,30,40", "justify-between keeps gap on overflow")
-- center with overflow centres around the middle (like CSS)
t.assert_eq(pos(compute("flex justify-center w-2", { A })), "-1,0,10,20", "justify-center with overflow goes negative (w-2 = 8px, item 10px)")

-- justify in a column uses the height: container 64 high (h-16), A+B = 60 + 0 gap, free 4
t.assert_eq(pos(compute("flex flex-col justify-end h-16", { A, B })), "0,4,10,20 0,24,30,40", "column justify-end")

-- items on the cross axis: row container 100 high (h-25)
t.assert_eq(pos(compute("flex h-25", { A, B })), "0,0,10,20 10,0,30,40", "items defaults to start")
t.assert_eq(pos(compute("flex items-center h-25", { A, B })), "0,40,10,20 10,30,30,40", "items-center")
t.assert_eq(pos(compute("flex items-end h-25", { A, B })), "0,80,10,20 10,60,30,40", "items-end")
t.assert_eq(pos(compute("flex items-stretch h-25", { A, B })), "0,0,10,100 10,0,30,100", "items-stretch fills the cross axis")
-- stretch with an auto-sized container stretches to the tallest item
t.assert_eq(pos(compute("flex items-stretch", { A, B })), "0,0,10,40 10,0,30,40", "items-stretch to the tallest item")
-- stretch in a column changes widths
t.assert_eq(pos(compute("flex flex-col items-stretch w-20", { A, B })), "0,0,80,20 0,20,80,40", "column items-stretch sets widths")

-- stretch respects padding
t.assert_eq(pos(compute("flex items-stretch h-25 p-2", { A })), "8,8,10,84", "stretch fills the padded inner height")

-- empty container: just padding / explicit size
r = compute("flex p-2", {})
t.assert_eq(#r.items, 0, "no items")
t.assert_eq(size(r), "16x16", "empty container is padding only")

-- non-flex style is treated as the default row layout (callers decide whether to lay out)
t.assert_eq(pos(L.Compute({}, { A, B })), "0,0,10,20 10,0,30,40", "empty style behaves like a plain row")

-- sizes are not mutated
local input = { A }
compute("flex items-stretch h-25", input)
t.assert_eq(input[1][2], 20, "input sizes are not mutated")

t.finish()
