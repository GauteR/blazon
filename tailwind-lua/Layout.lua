-- Flex layout maths. Pure Lua (no WoW API): sizes in, positions out.
--
--   Layout.Compute(style, sizes) -> { items = { {x, y, w, h}, ... }, width, height }
--
-- style: a resolved style table (direction, gap, justify, items, padding, width, height).
-- sizes: array of { width, height } for the children, in order.
-- Positions are offsets from the container's top-left corner, y growing downwards.
-- Without an explicit width or height the container fits its content plus padding.
TailwindLUA = TailwindLUA or {}
local TW = TailwindLUA

TW.Layout = TW.Layout or {}
local L = TW.Layout

local NO_PADDING = { top = 0, right = 0, bottom = 0, left = 0 }

function L.Compute(style, sizes)
  style = style or {}
  local pad = style.padding or NO_PADDING
  local gap = style.gap or 0
  local row = (style.direction or "row") == "row"
  local n = #sizes

  -- main axis = the direction children flow in, cross axis = the other one
  local mainTotal, crossMax = 0, 0
  for i = 1, n do
    local w, h = sizes[i][1], sizes[i][2]
    local main, cross = w, h
    if not row then main, cross = h, w end
    mainTotal = mainTotal + main
    if cross > crossMax then crossMax = cross end
  end
  if n > 1 then mainTotal = mainTotal + gap * (n - 1) end

  local padMain = row and (pad.left + pad.right) or (pad.top + pad.bottom)
  local padCross = row and (pad.top + pad.bottom) or (pad.left + pad.right)
  local padMainStart = row and pad.left or pad.top
  local padCrossStart = row and pad.top or pad.left

  local explicitMain = row and style.width or style.height
  local explicitCross = row and style.height or style.width
  local containerMain = explicitMain or (mainTotal + padMain)
  local containerCross = explicitCross or (crossMax + padCross)
  local innerMain = containerMain - padMain
  local innerCross = containerCross - padCross

  local free = innerMain - mainTotal
  local offset, spacing = 0, gap
  local justify = style.justify or "start"
  if justify == "center" then
    offset = free / 2
  elseif justify == "end" then
    offset = free
  elseif justify == "between" and n > 1 and free > 0 then
    spacing = gap + free / (n - 1)
  end

  local align = style.items or "start"
  local items = {}
  local cursor = padMainStart + offset
  for i = 1, n do
    local w, h = sizes[i][1], sizes[i][2]
    local main, cross = w, h
    if not row then main, cross = h, w end

    if align == "stretch" then cross = innerCross end
    local crossPos = padCrossStart
    if align == "center" then
      crossPos = crossPos + (innerCross - cross) / 2
    elseif align == "end" then
      crossPos = crossPos + (innerCross - cross)
    end

    if row then
      items[i] = { x = cursor, y = crossPos, w = main, h = cross }
    else
      items[i] = { x = crossPos, y = cursor, w = cross, h = main }
    end
    cursor = cursor + main + spacing
  end

  local width, height = containerMain, containerCross
  if not row then width, height = containerCross, containerMain end
  return { items = items, width = width, height = height }
end
