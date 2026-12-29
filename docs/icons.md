---
title: Icons
nav_order: 4
---

# Icons

Icons come from the game client: Blazon ships no icon files, so this page lists names and IDs only, never pictures. The syntax is described under [Icons in the class reference](CLASSES.md#icons); `/bzdemo icons` shows them drawn.

This is a short list of classes that are used in the demo window, not every icon the client has (there are tens of thousands of spell and item icons). Find other IDs with `/dump C_Spell.GetSpellInfo("Fireball")` or on a database site, and other names with `/dump C_Texture.GetAtlasInfo("name")`.

## Spells

| Class | Spell |
| --- | --- |
| `icon-[spell:133]` | Fireball |
| `icon-[spell:2061]` | Flash Heal |

## Items

| Class | Item |
| --- | --- |
| `icon-[item:6948]` | Hearthstone |

## Textures

| Class | File |
| --- | --- |
| `icon-[texture:Interface/Icons/INV_Misc_Bag_08]` | A bag |
| `icon-[texture:Interface/Icons/INV_Misc_QuestionMark]` | The question mark, which Blazon also shows for an icon it cannot find |

## Atlases

The client has about 17,000 atlases (`#C_Texture.GetAtlasElements()` was 16858 in Forever). Browse them all with `/bzdemo atlases`, or read the [full list of names](research/atlases-forever-16001.txt) (sorted, one per line, from the Forever client on 2026-12-30; it changes with the client build). These names exist in the Forever client; the check marks and the red X are also drawn in the demo. The picture descriptions follow the names, so look at one before you rely on it. Check a name with `/run print(C_Texture.GetAtlasInfo("name") ~= nil)`.

### Common icons

| Class | Picture |
| --- | --- |
| `icon-[atlas:common-icon-checkmark]` | Green check mark |
| `icon-[atlas:common-icon-redx]` | Red X |
| `icon-[atlas:common-icon-forwardarrow]` | Forward arrow |
| `icon-[atlas:common-icon-backarrow]` | Back arrow |
| `icon-[atlas:common-icon-undo]` | Undo |
| `icon-[atlas:common-icon-zoomin]` | Zoom in |
| `icon-[atlas:common-icon-zoomout]` | Zoom out |
| `icon-[atlas:common-icon-rotateleft]` | Rotate left |
| `icon-[atlas:common-icon-rotateright]` | Rotate right |

### Checkboxes

| Class | Picture |
| --- | --- |
| `icon-[atlas:checkbox-minimal]` | Checkbox |
| `icon-[atlas:checkmark-minimal]` | Check mark |
| `icon-[atlas:checkmark-minimal-disabled]` | Check mark, disabled |

### Arrows and buttons

| Class | Picture |
| --- | --- |
| `icon-[atlas:Options_ListExpand_Right]` | Expand arrow, pointing right |
| `icon-[atlas:Options_ListExpand_Right_Expanded]` | Expand arrow, expanded |
| `icon-[atlas:RedButton-Exit]` | Red close button |
| `icon-[atlas:UI-HUD-ActionBar-IconFrame]` | Action bar icon frame |

### Quests

| Class | Picture |
| --- | --- |
| `icon-[atlas:QuestNormal]` | Quest available |
| `icon-[atlas:QuestTurnin]` | Quest turn in |
| `icon-[atlas:QuestLegendary]` | Legendary quest |
| `icon-[atlas:Quest-Campaign-Available]` | Campaign quest available |

### Roles

| Class | Picture |
| --- | --- |
| `icon-[atlas:UI-LFG-RoleIcon-Tank]` | Tank |
| `icon-[atlas:UI-LFG-RoleIcon-Healer]` | Healer |
| `icon-[atlas:UI-LFG-RoleIcon-DPS]` | Damage dealer |
