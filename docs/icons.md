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

| Class | Picture |
| --- | --- |
| `icon-[atlas:common-icon-checkmark]` | A green check mark |

Not yet checked in the Forever client: if the name is missing there, the frame shows the question mark.

| Class | Picture |
| --- | --- |
| `icon-[atlas:common-icon-redx]` | A red X |
