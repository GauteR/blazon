local here = arg and arg[0] or "tests/test_demo.lua"
local dir = here:match("^(.*)[/\\]") or "."
local t = dofile(dir .. "/helper.lua").new(here)
local fakes = dofile(dir .. "/fakes.lua")

local FILES = { "Config.lua", "Tokens.lua", "Values.lua", "Size.lua", "Parser.lua", "Style.lua", "Layout.lua", "Position.lua", "Case.lua", "Contrast.lua", "Round.lua", "Decoration.lua", "Apply.lua", "Widgets.lua", "Presets.lua", "Demo.lua" }

-- DEMO = false (default): nothing registered
fakes.install()
local BZ = t.load(FILES)
t.assert_eq(BZ.Config.DEMO, false, "DEMO is off by default")
t.assert_eq(SlashCmdList.BZDEMO, nil, "no slash command when DEMO is off")

-- DEMO = true: slash command toggles a window that Escape can close
local env = fakes.install()
-- Client API stubs for the Icons page: unknown IDs and atlases return nil, like the client.
C_Spell = { GetSpellTexture = function(id) return ({ [133] = 135812, [2061] = 135907 })[id] end }
C_Item = { GetItemIconByID = function(id) return ({ [6948] = 134414 })[id] end }
local ATLASES, known = {}, { ["common-icon-redx"] = true }
for i = 1, 100 do ATLASES[i] = string.format("atlas-%03d", i); known[ATLASES[i]] = true end
ATLASES[#ATLASES + 1] = "common-icon-checkmark"; known["common-icon-checkmark"] = true
ATLASES[#ATLASES + 1] = "Common-Icon-RedX"; known["Common-Icon-RedX"] = true
C_Texture = { GetAtlasElements = function() return ATLASES end, GetAtlasInfo = function(name) return known[name] and { width = 16, height = 16 } or nil end }
Blazon = nil
dofile(dir .. "/../blazon/Config.lua")
Blazon.Config.DEMO = true
for i = 2, #FILES do dofile(dir .. "/../blazon/" .. FILES[i]) end
t.assert_eq(type(SlashCmdList.BZDEMO), "function", "slash handler registered when DEMO is on")
t.assert_eq(SLASH_BZDEMO1, "/bzdemo", "slash command is /bzdemo")

local before = #UISpecialFrames
SlashCmdList.BZDEMO("")
t.assert_eq(#UISpecialFrames, before + 1, "demo window registered for Escape")
local win = Blazon.Demo.frame
t.assert_eq(win ~= nil and win:IsShown(), true, "first call shows the window")
SlashCmdList.BZDEMO("")
t.assert_eq(win:IsShown(), false, "second call hides it")
SlashCmdList.BZDEMO("")
t.assert_eq(#UISpecialFrames, before + 1, "window is built only once")

-- Kitchen sink: tabs switch pages, /bzdemo <page> opens a page
local Demo = Blazon.Demo
t.assert_eq(Demo.current, 1, "the first page is selected")
t.assert_eq(Demo.frame.content ~= nil, true, "window has content")
local pagesCount = 0
for i = 1, 20 do
  local ok = Demo.Select(i)
  if ok then pagesCount = pagesCount + 1 end
end
t.assert_eq(pagesCount, 11, "eleven pages")
t.assert_eq(Demo.Select(99), false, "an unknown page index is refused")
t.assert_eq(Demo.Select("text"), true, "pages can be selected by name")
t.assert_eq(Demo.current, 5, "text is page 5")
SlashCmdList.BZDEMO("position")
t.assert_eq(Demo.current, 6, "/bzdemo position opens that page")
t.assert_eq(Demo.frame:IsShown(), true, "and shows the window")
SlashCmdList.BZDEMO("")
t.assert_eq(Demo.frame:IsShown(), false, "no argument toggles")
SlashCmdList.BZDEMO("")

-- Icons page: the sources draw, tint and opacity reach the picture, hover swaps it, a missing icon shows the question mark
t.assert_eq(Demo.Select("icons"), true, "the Icons page can be selected by name")
t.assert_eq(Demo.current, 10, "icons is page 10")
local ic = Demo.icons
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"
local function pic(frame) return frame.textures[1] end
t.assert_eq(pic(ic.spell).texture, 135812, "the spell sample shows the spell icon")
t.assert_eq(pic(ic.item).texture, 134414, "the item sample shows the item icon")
t.assert_eq(pic(ic.atlas).atlas, "common-icon-checkmark", "the atlas sample shows the atlas")
t.assert_eq(pic(ic.texture).texture, "Interface\\Icons\\INV_Misc_Bag_08", "the texture sample shows the file")
local tint = pic(ic.tint).vertex
t.assert_eq(tint[1] > 0.9 and tint[3] < 0.3, true, "text-amber-400 tints the picture")
t.assert_eq(ic.faded.alpha, 0.5, "opacity-50 fades the icon")
t.assert_eq(pic(ic.swap).texture, 135812, "the swap sample starts with the first spell")
ic.swap:Fire("OnEnter")
t.assert_eq(pic(ic.swap).texture, 135907, "hover: swaps the picture")
ic.swap:Fire("OnLeave")
t.assert_eq(pic(ic.swap).texture, 135812, "and leaving brings the first one back")
t.assert_eq(pic(ic.missing).texture, QUESTION, "an unknown spell ID shows the question mark")

-- Blazon.Icon: a picture set from code, with a border and a desaturated copy
t.assert_eq(ic.coded.icon.texture, "Interface\\Icons\\INV_Misc_Bag_08", "BZ.Icon shows the texture given in opts")
t.assert_eq(ic.codedGrey.icon.desaturated, true, "the second BZ.Icon is desaturated")
-- icon buttons: the class draws the picture, hover swaps it, a click is counted
t.assert_eq(pic(ic.button).texture, 135812, "the icon button shows the spell icon")
ic.button:Fire("OnEnter")
t.assert_eq(pic(ic.button).texture, 135907, "hovering the icon button swaps the picture")
ic.button:Fire("OnLeave")
t.assert_eq(ic.counter:GetText(), "Clicks: 0", "the counter starts at zero")
ic.button:Fire("OnClick")
ic.button:Fire("OnClick")
t.assert_eq(ic.counter:GetText(), "Clicks: 2", "each click is counted")
t.assert_eq(ic.disabled.alpha, 0.4, "the disabled icon button is faded")
t.assert_eq(ic.labelled:GetWidth() >= 150, true, "the labelled button is wide enough for icon and label")
t.assert_eq(pic(ic.labelled.iconBox).texture, 134414, "the button with a label has its item icon")
t.assert_eq(ic.labelled:GetText(), "Hearthstone", "and its label")

-- Atlases page: a browser for every atlas name the client lists
t.assert_eq(Demo.Select("atlases"), true, "the Atlases page can be selected by name")
t.assert_eq(Demo.current, 11, "atlases is page 11")
local at = Demo.atlases
local function rowName(i) return at.rows[i].nameText:GetText() end
t.assert_eq(at.count:GetText(), "1-" .. #at.rows .. " of 102", "the counter shows the first page and the total")
t.assert_eq(rowName(1), "atlas-001", "the first row is the first atlas")
t.assert_eq(pic(at.rows[1].iconBox).atlas, "atlas-001", "and its picture is that atlas")
at.next:Fire("OnClick")
t.assert_eq(rowName(1), "atlas-" .. string.format("%03d", #at.rows + 1), "Next shows the following names")
at.prev:Fire("OnClick")
t.assert_eq(rowName(1), "atlas-001", "Prev goes back")
at.prev:Fire("OnClick")
t.assert_eq(rowName(1), "atlas-001", "Prev stops at the first page")
at.search:SetText("redx")
at.search:Fire("OnTextChanged")
t.assert_eq(at.count:GetText(), "1-1 of 1", "the filter ignores case and narrows the list")
t.assert_eq(rowName(1), "Common-Icon-RedX", "and shows the match")
t.assert_eq(at.rows[2].frame:IsShown(), false, "unused rows are hidden")
at.search:SetText("nothing-like-this")
at.search:Fire("OnTextChanged")
t.assert_eq(at.count:GetText(), "0 of 0", "no match says so")
at.search:SetText("icon")
at.search:Fire("OnTextChanged")
at.copy:Fire("OnClick")
t.assert_eq(at.copyBox:GetText(), "common-icon-checkmark\nCommon-Icon-RedX", "Copy puts every filtered name in a box, one per line")
t.assert_eq(at.copyBox.highlighted, true, "and selects it")
at.search:SetText("")
at.search:Fire("OnTextChanged")
local printed
local realPrint = print
print = function(...) printed = table.concat({ ... }, " ") end
at.rows[1].frame:Fire("OnClick")
print = realPrint
t.assert_eq(printed, "icon-[atlas:atlas-001]", "clicking a row prints its class")

-- Ten tabs fit in the window: the last one ends inside the page width (12px margin)
do
  local last = Demo.pages[#Demo.pages].tab
  local q = last.points[#last.points]
  t.assert_eq(12 + q[4] + last:GetWidth() <= 668, true, "the tab strip ends inside the window")
end

-- Variants page: stacked, focus, first/last and group samples react
t.assert_eq(Demo.Select("variants"), true, "the Variants page can be selected by name")
local vr = Demo.variants
local function red(f) return math.floor(f.backdropColor[1] * 255 + 0.5) end
t.assert_eq(red(vr.off), 0x0f, "the disabled sample starts disabled")
vr.off:Fire("OnEnter")
t.assert_eq(red(vr.off), 0xdc, "hover:disabled: shows when the disabled button is hovered")
vr.focusBox:SetFocused(true)
t.assert_eq(vr.focusBox.backdropBorderColor[1] > 0.9, true, "focus: gives the box an amber border")
vr.focusBox:SetFocused(false)
local cardSquare
for _, f in ipairs(env.frames) do if f.parent == vr.card and f.backdropColor then cardSquare = f end end
vr.card:Fire("OnEnter")
t.assert_eq(red(cardSquare), 0xfb, "group-hover: restyles the square")
vr.card:Fire("OnLeave")
local kids = vr.chips.bz.children
t.assert_eq(red(kids[1]), 0x22, "first: colours the first chip")
t.assert_eq(red(kids[#kids]), 0xef, "last: colours the last chip")
t.assert_eq(red(kids[2]), 0x47, "and a middle chip stays plain")

-- Sizes page: the buttons resize the boxes, and the percentage children follow the parent
t.assert_eq(Demo.Select("sizes"), true, "the Sizes page can be selected by name")
local sz = Demo.sizes
local function widthOf(f) return f.width end
t.assert_eq(widthOf(sz.stage), 300, "the stage starts at 300 wide")
local function clickButton(text)
  for _, b in ipairs(env.frames) do
    if b.parent == sz.row and b.GetText and b:GetText() == text then b:Fire("OnClick") return end
  end
  error("no button " .. text)
end
clickButton("Wider")
t.assert_eq(widthOf(sz.stage), 360, "Wider adds 60")
t.assert_eq(widthOf(sz.clamp), 360, "the clamp sample is as wide as the stage")
clickButton("Narrower")
clickButton("Narrower")
clickButton("Narrower")
clickButton("Narrower")
clickButton("Narrower")
t.assert_eq(widthOf(sz.stage), 100, "Narrower stops at 100")
local half
for _, f in ipairs(env.frames) do
  if f.parent == sz.stage and f.bz and f.bz.classes and f.bz.classes:find("w%-1/2", 1) then half = f end
end
sz.stage:Fire("OnSizeChanged", 100, 80)
t.assert_eq(half and half.width, 50, "w-1/2 child is half of the resized stage")

-- Every sample on every page stays inside the page. Pages clip their children (overflow-hidden),
-- so a sample that is too big or too low would be cut off in the client without any error.
local D = Blazon.Demo
local BOTTOM_ROOM = 12 -- samples keep some air above the bottom edge
SlashCmdList.BZDEMO("") -- builds the window
t.assert_eq(D.PAGE_HEIGHT > 0, true, "the page has a height")
for i, page in ipairs(D.pages) do
  t.assert_eq(page.frame:DoesClipChildren(), true, page.name .. " page clips its children")
  local function check(child, w, h)
    local pt = child.points[1]
    if not (pt and pt[1] == "TOPLEFT") then return end
    local right, bottom = pt[4] + w, -pt[5] + h
    if bottom > D.PAGE_HEIGHT - BOTTOM_ROOM or (w > 0 and right > D.PAGE_WIDTH) then
      t.assert_eq(false, true, string.format("%s page: a sample ends at %gx%g, outside the %gx%g page", page.name, right, bottom, D.PAGE_WIDTH, D.PAGE_HEIGHT))
    end
  end
  for _, f in ipairs(env.frames) do
    if f.parent == page.frame then check(f, f:GetWidth(), f:GetHeight()) end
  end
  for _, fs in ipairs(env.fontStrings) do
    if fs.parent == page.frame then check(fs, 0, (fs.height and fs.height > 0) and fs.height or fs.font[2]) end
  end
end
t.assert_eq(true, true, "all demo samples fit their page")

-- Complementary colour (hue + 180 degrees)
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end
t.assert_eq(hex(Demo.Complement({ 1, 0, 0 })), "00ffff", "red <-> cyan")
t.assert_eq(hex(Demo.Complement({ 0, 0, 1 })), "ffff00", "blue <-> yellow")
t.assert_eq(hex(Demo.Complement({ 1, 1, 1 })), "ffffff", "white is its own complement")
t.assert_eq(hex(Demo.Complement({ 0.5, 0.5, 0.5 })), "808080", "grey is its own complement")
t.assert_eq(hex(Demo.Complement(Demo.Complement({ 59 / 255, 130 / 255, 246 / 255 }))), "3b82f6", "the complement of the complement is the colour")

-- Captions wrap: every caption has a width that ends inside the page (680 wide, 12px margin)
do
  local env2 = fakes.install()
  Blazon = nil
  dofile(dir .. "/../blazon/Config.lua")
  Blazon.Config.DEMO = true
  for i = 2, #FILES do
    if FILES[i] == "Demo.lua" then
      local realText
      local captions = {}
      realText = Blazon.Text
      Blazon.Text = function(parent, classes, text, opts)
        if classes:find("text-slate-400", 1, true) and classes:find("top-[", 1, true) then
          captions[#captions + 1] = classes
        end
        return realText(parent, classes, text, opts)
      end
      dofile(dir .. "/../blazon/" .. FILES[i])
      SlashCmdList.BZDEMO("")
      for page = 1, 11 do Blazon.Demo.Select(page) end
      t.assert_eq(#captions > 10, true, "the demo pages have captions")
      local worst
      for _, classes in ipairs(captions) do
        local x = tonumber(classes:match("left%-%[(%d+)px%]"))
        local w = tonumber(classes:match("w%-%[(%d+)px%]"))
        if not (x and w and x + w <= 668) then worst = worst or classes end
      end
      t.assert_eq(worst, nil, "every caption has a width that ends inside the page")
    else
      dofile(dir .. "/../blazon/" .. FILES[i])
    end
  end
end

t.finish()
