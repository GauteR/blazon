# Text-related APIs on Classic-based clients ("Forever", Interface 16001)

Researched 2026-12-25. Purpose: decide which Tailwind CSS typography utilities a Lua UI library can support.

## Method and source reliability

- Primary source: Blizzard UI source mirror, https://github.com/Gethe/wow-ui-source, branches `classic_era` and `forever`. The `Blizzard_APIDocumentationGenerated` files list what the client exposes to Lua; `Blizzard_Fonts_Shared` holds the font XML. Raw files were read through the GitHub contents API.
- Secondary source: https://warcraft.wiki.gg (community maintained). Its per-API pages carry a header listing the flavours where a method is documented: "standard", "forever 1.60.2 (71347)", "mists 5.5.4", "tbc 2.5.6" and "vanilla 1.15.9". These pages are mostly bare signatures with no prose; behaviour claims below that come only from the wiki are labelled "wiki".
- Caveat on the `forever` branch: it contains `Mainline/` and `Camelot/` sub-folders and no `Classic/` folder, so it looks mainline-derived. I could not confirm from the mirror which font "family" folder a real Forever client loads. Facts below are therefore stated per branch where they differ. Anything depending on that is listed under "Unverified".
- "Exists on Classic" below means: documented in the `classic_era` branch API docs (strongest evidence), and/or listed for forever/mists/tbc/vanilla on the wiki header. Presence in docs proves the method exists; it does not describe rendering behaviour.

## Summary table

| Item | Classic status | Takeaway |
| --- | --- | --- |
| SetJustifyH / SetJustifyV | yes | LEFT/CENTER/RIGHT and TOP/MIDDLE/BOTTOM; native |
| SetSpacing | yes | Line spacing (extra space between lines), not letter spacing |
| SetWordWrap, SetNonSpaceWrap, SetIndentedWordWrap | yes | Native wrap toggles; exact semantics need in-game check |
| SetMaxLines, IsTruncated, GetNumLines | yes | Native line clamp; ellipsis behaviour unverified |
| SetShadowColor / SetShadowOffset | yes | Native single drop shadow |
| SetFont flags | yes | OUTLINE, THICKOUTLINE, MONOCHROME (wiki); also SLUG on recent clients (wiki) |
| GetStringWidth/Height, GetUnboundedStringWidth, GetWrappedWidth | yes | Native measurement; usable for fit and truncation logic |
| SetTextColor, SetAlpha | yes | Native |
| Letter spacing, synthetic bold/italic, underline, strikethrough | no | No API or escape sequence found; font-file and texture workarounds only |
| Shipped fonts | yes | One Latin family (FRIZQT__) plus ARIALN, MORPHEUS, SKURRI; no bold, italic or monospace file |
| string.upper/lower with UTF-8 | unknown | Lua byte-level functions; WoW-specific behaviour for ae/oe/aa unconfirmed |
| C_VoiceChat.SpeakText and C_TTSSettings | yes (classic_era docs) | Present in docs; whether TTS works at runtime is unverified |
| uiScale / useUiScale CVars | yes (wiki) | Scale whole UI; no per-text-scale CVar found |

## 1. FontString / FontInstance methods

All names below appear in `SimpleFontStringAPIDocumentation.lua` and/or `SimpleFontAPIDocumentation.lua` on the `classic_era` branch (56 functions in the FontString file) and on the `forever` branch (59 functions; extras include `SetDesaturateEmbeddedTextures`).

| Method | Signature (Blizzard docs) | Classic | Notes |
| --- | --- | --- | --- |
| SetJustifyH | `SetJustifyH(justifyH: JustifyHorizontal)` | yes | Wiki: values `LEFT`, `CENTER`, `RIGHT`. Enum values are not defined in the generated docs; they come from the wiki. |
| SetJustifyV | `SetJustifyV(justifyV: JustifyVertical)` | yes | Expected values `TOP`, `MIDDLE`, `BOTTOM` (not verified on a wiki page in this pass). Only meaningful when the FontString has a height larger than its text. |
| SetSpacing | `SetSpacing(spacing: uiUnit)` | yes | Wiki page is a bare signature. Line spacing, per common usage; the docs give no prose. Confirm in game. |
| SetWordWrap | `SetWordWrap(wrap: bool)` | yes | `CanWordWrap()` is the getter. |
| SetNonSpaceWrap | `SetNonSpaceWrap(wrap: bool)` | yes | `CanNonSpaceWrap()` is the getter. Intended for wrapping text without spaces (e.g. CJK); behaviour on Latin text unverified. |
| SetIndentedWordWrap | `SetIndentedWordWrap(wrap: bool)` | yes | Also on SimpleFontAPI. |
| SetMaxLines | `SetMaxLines(maxLines: number)` | yes | `GetMaxLines`, `GetNumLines`, `IsTruncated` also exist. Wiki page has no prose. |
| SetShadowColor | `SetShadowColor(r, g, b [, a])` | yes | Alpha is `SingleColorValue`, nilable. |
| SetShadowOffset | `SetShadowOffset(x, y)` | yes | One shadow only. Blizzard fonts use offset (1, -1) with black. |
| SetFont | `success = SetFont(fontFile, fontHeight, flags)` | yes | Docs mark `flags` as `TBFFlags`, nilable for FontString. `RequiresValidFontAsset` and `RequiresValidFontHeight` are set, so an invalid path or height errors or returns false. |
| GetFont | `fontFile, fontHeight, flags = GetFont()` | yes | |
| GetStringWidth | `width = GetStringWidth()` | yes | Width of the text as laid out (bounded by wrap width if wrapping). |
| GetStringHeight | `height = GetStringHeight()` | yes | |
| GetUnboundedStringWidth | `width = GetUnboundedStringWidth()` | yes | Width ignoring wrap. Also `GetUnboundedStringWidthForText(text)` exists. |
| GetWrappedWidth | `width = GetWrappedWidth()` | yes | |
| SetTextColor | `SetTextColor(r, g, b [, a])` | yes | |
| SetAlpha | `SetAlpha(alpha: SingleColorValue)` | yes | On SimpleFontAPI (FontInstance) and on Region. |

Other relevant methods present on both branches: `SetFontObject`, `SetFontHeight`, `SetTextHeight`, `SetTextScale`, `GetTextScale`, `SetFormattedText`, `SetTextToFit`, `GetLineHeight`, `SetRotation`, `SetAlphaGradient`, `FindCharacterIndexAtCoordinate`, `CalculateScreenAreaFromCharacterSpan`.

SetFont flags (wiki, https://warcraft.wiki.gg/wiki/API_FontInstance_SetFont):
- Values listed: `""`, `MONOCHROME`, `OUTLINE`, `THICKOUTLINE`, and `SLUG`. Combination is comma separated, e.g. `"OUTLINE, MONOCHROME"`.
- Since patch 10.0.0 (retail) the flags argument is no longer optional; pass `nil` or `""` for none. Whether Classic-based builds enforce the same is unverified.
- Blizzard XML (`Blizzard_Fonts_Shared`, classic_era) expresses the same ideas as attributes: `outline="NORMAL"` (263 uses), `outline="THICK"` (65 uses) and `monochrome="true"` (10 uses). The XSD (`Blizzard_SharedXML/UI.xsd`) declares `monochrome`. This confirms the engine has outline, thick outline and monochrome rendering, but not the exact flag strings accepted by `SetFont` on Classic.
- Whether `SLUG` exists on Classic-based clients is unknown.

Sources:
- https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleFontStringAPIDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleFontStringAPIDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleFontAPIDocumentation.lua
- https://warcraft.wiki.gg/wiki/UIOBJECT_FontString
- https://warcraft.wiki.gg/wiki/API_FontString_SetSpacing
- https://warcraft.wiki.gg/wiki/API_FontString_SetMaxLines
- https://warcraft.wiki.gg/wiki/API_FontString_SetWordWrap
- https://warcraft.wiki.gg/wiki/API_FontInstance_SetJustifyH
- https://warcraft.wiki.gg/wiki/API_FontInstance_SetFont

## 2. Letter spacing, bold/italic, underline, strikethrough

Result: no API found for any of these. Nothing in the FontString or Font API lists (above) covers letter spacing/tracking, synthetic bold/italic, underline or strikethrough. `SetSpacing` is the only "spacing" method and it is line spacing, so it must not be mapped to `tracking-*`.

Escape sequences (wiki, https://warcraft.wiki.gg/wiki/UI_escape_sequences). The page lists only:
- `|cAARRGGBBtext|r` colour; alpha "is currently ignored and should be `FF`"
- `|cn<colorname>:text|r` named colour (retail-oriented; Classic availability unknown)
- `|Tpath:height[:width...]|t` inline texture
- `|A:atlas:height:width...|a` inline atlas (Classic availability unknown)
- `|n` newline, `||` literal pipe, `|H...|h` hyperlinks (separate page)
- `|Wtext|w` word-wrap hint (retail-oriented; Classic availability unknown)

The page has no underline, strikethrough, bold or italic sequence. The page notes no Classic availability for any entry.

Possible workarounds (not APIs): draw a 1px Texture across the string using `GetStringWidth` and the line height for underline/line-through (single-line text only; wrapped text needs per-line geometry that is not exposed except via `CalculateScreenAreaFromCharacterSpan`, which exists in the docs); fake bold by drawing the text twice with a 1px offset; no fake italic exists. Tracking could only be faked by one FontString per character (costly, breaks kerning and wrapping).

## 3. Fonts shipped with the client

Source: `Blizzard_Fonts_Shared` XML on `classic_era` (and `forever` for comparison). Directory: https://github.com/Gethe/wow-ui-source/tree/classic_era/Interface/AddOns/Blizzard_Fonts_Shared

Global font path variables (`Shared/GameFonts.xml`, classic_era), locale dependent. For non-CJK, non-Russian locales (so including Norwegian, enUS):
- `STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"`
- `UNIT_NAME_FONT = "Fonts\\FRIZQT__.TTF"`
- `DAMAGE_TEXT_FONT = "Fonts\\FRIZQT__.TTF"`
- `NAMEPLATE_FONT = "GameFontWhite"`
- koKR: 2002.TTF / 2002B.TTF / K_Damage.TTF; zhCN: ARKai_T.ttf / ARKai_C.ttf; zhTW: blei00d.TTF / bKAI00M.TTF; ruRU: FRIZQT___CYR.TTF.
- On the `forever` branch `STANDARD_TEXT_FONT` uses the same locale table (FRIZQT__.TTF for the default branch).

Distinct font files referenced in the XML (classic_era): `FRIZQT__.TTF`, `FRIZQT___CYR.TTF`, `ARIALN.TTF`, `MORPHEUS.TTF`, `MORPHEUS_CYR.TTF`, `SKURRI.TTF` (one reference on forever), `SKURRI_CYR.TTF`, `2002.TTF`, `2002B.TTF`, `K_Pagetext.TTF`, `K_Damage.TTF`, `ARKai_T.ttf`, `ARKai_C.ttf`, `ARHei.ttf`, `bHEI00M.TTF`, `bHEI01B.TTF`, `bKAI00M.TTF`, `blei00d.TTF`. The forever branch references the same set. `ARIALN.TTF` is used by `NumberFont_*` families (roman alphabet), including the classic-only `NumberFont_OutlineThick_Mono_Small` (12 pt, thick outline, monochrome).

No bold, italic or monospace font file appears in any Blizzard font definition. "Mono" in font names refers to the `monochrome` (no antialiasing) flag, not a fixed-width face. Therefore a `font-mono` mapping to a true monospace face is not possible with shipped fonts; the only candidates would be addon-bundled fonts (licence per font must be checked) or ARIALN (a narrow sans, not fixed width). Fixed-width behaviour is unverified for any shipped font.

Built-in font objects (classic_era `Shared/FontStyles.xml`, `Shared/Fonts.xml`; roman alphabet; shadow (1, -1) black unless noted):

| Font object | Inherits | Face | Size | Colour |
| --- | --- | --- | --- | --- |
| GameFontNormal | SystemFont_Shadow_Med1 | FRIZQT__ | 12 | NORMAL_FONT_COLOR (gold) |
| GameFontHighlight | GameFontNormal | FRIZQT__ | 12 | WHITE_FONT_COLOR |
| GameFontNormalSmall | SystemFont_Shadow_Small | FRIZQT__ | 10 | NORMAL_FONT_COLOR |
| GameFontHighlightSmall | GameFontNormalSmall | FRIZQT__ | 10 | white (inherits override) |
| GameFontNormalMed3 | SystemFont_Shadow_Med3 | FRIZQT__ | 14 | gold |
| GameFontNormalLarge | SystemFont_Shadow_Large | FRIZQT__ | 16 | r=1.0 g=0.82 b=0 |
| GameFontNormalHuge | SystemFont_Shadow_Huge1 | FRIZQT__ | 20 | gold |
| NumberFontNormal | NumberFont_Outline_Med | ARIALN | 14, outline | HIGHLIGHT_FONT_COLOR |
| NumberFontNormalSmall | NumberFont_OutlineThick_Mono_Small | ARIALN | 12, thick outline, monochrome | (see Classic/GameFontStyles.xml) |
| ChatFontNormal | NumberFont_Shadow_Med | ARIALN | 14 | (inherits) |
| SystemFont_Small | (family) | FRIZQT__ | 10 | n/a |
| SystemFont_Med1 | (family) | FRIZQT__ | 12 | n/a |

Sizes are for the roman alphabet; other alphabets use different faces and sizes. `NumberFontNormalSmall` colour was not read. `GameFontNormalSmall` and `GameFontHighlightSmall` heights come from the `SystemFont_Shadow_Small` family (10).

Also relevant: `Font.CreateFontFamily(name, members)` and, on `forever`, `GetFontInfo`/`GetFonts` exist in `FontDocumentation.lua`; `GetFontInfo`/`GetFonts` are absent on classic_era. `FontScriptInfo` includes `canBeUserScaled`.

## 4. UTF-8 and string.upper / string.lower

Status: unknown for Norwegian letters.

- Wiki `API_strupper` (https://warcraft.wiki.gg/wiki/API_strupper) says only: "Make all the lower case characters in a string upper case." It links to the Lua 5.1 manual and makes no statement on UTF-8 or locale.
- Wiki `API_strlenutf8` (https://warcraft.wiki.gg/wiki/API_strlenutf8) confirms that plain `strlen` counts bytes and miscounts accented text, and that `strlenutf8` exists as the helper. It says nothing about case conversion.
- Lua 5.1 string functions are byte-oriented. A community forum report (anecdotal, not authoritative) says `strupper` dropped non-ASCII characters while `strlower` did not. This is not confirmed by any Blizzard source or wiki page I could read.
- Blizzard API docs in the mirror expose `GetUTF8CursorPosition` (EditBox) and `strlenutf8`, but no UTF-8 upper/lower helper. A search for `utf8upper`/`utf8lower` in the Blizzard source found nothing.
- Third-party pure-Lua UTF-8 libraries exist (e.g. https://github.com/Road-block/UTF8 and a CurseForge "utf8" addon). Their licences were not checked here; per procurement rules, name and verify the licence before adopting either. A small self-written mapping table for ae/oe/aa (and other Latin-1 letters) is the licence-free alternative.

Practical consequence: `uppercase`/`lowercase` must not rely on `string.upper`/`string.lower` for non-ASCII text until tested in game; implement an explicit UTF-8 mapping for the needed letters (a/ae/o/oe/aa etc.) and use `strlenutf8` for character counts.

## 5. Text-to-speech and accessibility

Text-to-speech (Blizzard docs, classic_era `VoiceChatDocumentation.lua`):
- `C_VoiceChat.SpeakText(voiceID: number, text: cstring, rate: number, volume: number, overlap: bool = false)` exists on `classic_era` and `forever`. Companions: `C_VoiceChat.StopSpeakingText()`, `GetTtsVoices()`, `GetRemoteTtsVoices()`. Doc note: "SpeakText also supports XML TTS tags on Windows including bookmarks".
- `C_TTSSettings` exists on both branches with `GetSetting`, `GetSpeechRate`, `GetSpeechVolume`, `GetVoiceOptionID`, `GetVoiceOptionName`, `GetChannelEnabled`, `GetChatTypeEnabled`, `GetCharacterSettingsSaved`, and setters.
- Wiki (https://warcraft.wiki.gg/wiki/API_C_VoiceChat.SpeakText) shows the API listed for mists, tbc and vanilla builds. It adds: nearly simultaneous queued messages can play out of order. It lists `destination` removed and `overlap` added in retail 12.0.0, which matches the 5-argument signature in the classic_era docs.
- Documentation presence does not prove TTS is usable on every Classic client (voice availability depends on OS voices and the client's voice-chat feature set). Treat as unverified at runtime.
- No screen-reader hook API was found in the docs reviewed. None is assumed.

Scale and text settings:
- CVars `useUiScale` and `uiScale` (wiki, https://warcraft.wiki.gg/wiki/CVar_uiScale): `uiScale` sets UIParent scale "during future logins"; `useUiScale` must be 1 for it to take effect; values below 0.64 have no effect; addons cannot change it in combat (since 5.4.8). Neither name appears in the classic_era `CVarDocumentation.lua` (that file documents a few CVars only), so presence on Classic is by wiki only.
- `Font.CreateFontFamily` / `canBeUserScaled` suggest a user font-scale concept in the engine, but I found no documented CVar for a text-scale setting on Classic.
- A library should read effective scale at runtime with `UIParent:GetEffectiveScale()` rather than the CVar, and size text in font points only (no px-to-pt rem logic beyond a configurable base).
- High-contrast: no dedicated API found; use `SetTextColor` and outline/shadow flags.

Sources:
- https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_APIDocumentationGenerated/VoiceChatDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_APIDocumentationGenerated/TTSSettingsDocumentation.lua
- https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_APIDocumentationGenerated/CVarDocumentation.lua
- https://warcraft.wiki.gg/wiki/API_C_VoiceChat.SpeakText
- https://warcraft.wiki.gg/wiki/CVar_uiScale

## Verdict per Tailwind utility

| Utility | Verdict | How |
| --- | --- | --- |
| text-left / text-center / text-right | supported natively | `SetJustifyH("LEFT"/"CENTER"/"RIGHT")`; FontString needs a width for centre/right to be visible |
| align-top / align-middle / align-bottom | supported natively | `SetJustifyV("TOP"/"MIDDLE"/"BOTTOM")`; FontString needs explicit height |
| leading-* | workaround | `SetSpacing(px)` adds extra space between lines; map `leading-N` to `N - fontHeight` (clamp at 0). Line height below the font's natural height is not possible. Exact metric unverified |
| truncate | workaround | `SetWordWrap(false)` plus `SetMaxLines(1)` and a fixed width; ellipsis rendering unverified. Fallback: measure with `GetStringWidth` and cut manually (use UTF-8 aware slicing) |
| whitespace-nowrap | supported natively | `SetWordWrap(false)`; `SetNonSpaceWrap(false)` as well |
| line-clamp-N | supported natively (ellipsis unverified) | `SetMaxLines(N)` with wrap on; `IsTruncated()` reports clipping |
| text-shadow | supported natively | `SetShadowColor` + `SetShadowOffset`; a single shadow only, no blur |
| outline (text outline) | supported natively | `SetFont(file, size, "OUTLINE")` or `"THICKOUTLINE"`; black only, colour not settable |
| uppercase / lowercase | workaround | Transform the string yourself with a UTF-8 aware map; `string.upper/lower` behaviour on ae/oe/aa unknown |
| font-bold | not possible | No bold face shipped and no synthetic bold. Workarounds: bundled bold font (licence check), `THICKOUTLINE`, double-draw with 1px offset |
| italic | not possible | No italic face, no synthetic italic. Only a bundled italic font could do it |
| underline | workaround (implemented, single line) | Texture line sized from `GetStringWidth`; single line only |
| line-through | workaround (implemented, single line) | Same technique as underline, positioned at mid-height |
| tracking-* | not possible | No letter-spacing API. `SetSpacing` is line spacing. Per-character FontStrings are a costly emulation |
| font-sans | supported natively (implemented) | `STANDARD_TEXT_FONT` (FRIZQT__) or ARIALN |
| font-serif | workaround (implemented as MORPHEUS) | Shipped `MORPHEUS.TTF` (decorative) or `SKURRI.TTF`; neither is a general-purpose serif. Verify they are readable at small sizes |
| font-mono | not possible (shipped); implemented as ARIALN, the closest available | No fixed-width face shipped. Only a bundled font could provide it; `monochrome` flag is not monospace |

## Unverified / needs an in-game check

1. Which font family folder (Classic vs Mainline) a Forever client loads, and thus the exact font objects and sizes present. Check: `/dump GameFontNormal:GetFont()` and `/dump STANDARD_TEXT_FONT`.
2. Exact behaviour of `SetSpacing` (line spacing in UI units, can it be negative or fractional). Check: set values on a 3-line FontString and compare `GetStringHeight`.
3. `SetJustifyV` values `TOP`, `MIDDLE`, `BOTTOM` accepted on Forever (the wiki page for SetJustifyV was not read).
4. `SetMaxLines` with wrap on: does it append "..."? Does `SetWordWrap(false)` on a too-long string show an ellipsis or clip? Check `IsTruncated()` and the rendered text.
5. `SetNonSpaceWrap(true)` effect on a long unbroken Latin string.
6. `SetFont` accepted flag strings and combinations on Forever: `"OUTLINE"`, `"THICKOUTLINE"`, `"MONOCHROME"`, `"OUTLINE, MONOCHROME"`, `"OUTLINE,MONOCHROME"` (comma spacing), `""`, `nil`, and whether `SLUG` exists. Check the boolean return value of `SetFont`.
7. `string.upper` / `string.lower` / `strupper` / `strlower` on "aeoeaa" test strings containing the Norwegian letters (e.g. `/dump strupper("<test string with ae oe aa>")` and compare bytes); also whether `utf8` global or any UTF-8 case helper exists (`/dump utf8, string.utf8upper`).
8. Escape sequences on Forever: `|cn...:`, `|A:...|a`, `|W...|w`, and whether any undocumented underline or strikethrough sequence is accepted.
9. `C_VoiceChat.SpeakText` runtime availability and whether `GetTtsVoices()` returns voices on Forever.
10. `useUiScale`/`uiScale` CVars present on Forever (`/dump GetCVar("uiScale"), GetCVar("useUiScale")`), and whether any text-scale CVar exists.
11. Fixed-width behaviour of ARIALN (digits only) versus true monospace: render "iiii" and "WWWW" and compare widths.
12. Whether `GetStringWidth` includes the shadow offset or outline thickness (affects exact underline length and truncation maths).
13. Whether `FontString:SetTextToFit` and `GetUnboundedStringWidthForText` behave as expected on Forever (present in docs; behaviour not read).
