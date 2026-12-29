# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.6.1] - 2026-12-29

### Added

- `icon-[spell:ID]`, `icon-[item:ID]`, `icon-[atlas:name]` and `icon-[texture:path]`: show a client-provided icon on any frame, sized with `size-N`, tinted with `text-<colour>`, faded with `opacity-N` and placed with margin and flex; `hover:icon-[...]` swaps it, and an unknown ID or atlas shows the question mark (reported in `Config.STRICT`) (#44)
- `/bzdemo icons`: an Icons page in the demo window with spell, item, atlas and texture icons, sizes, tint, opacity, hover swap, the question mark fallback, `Blazon.Icon` and icon buttons; the tabs are 56px wide so eleven fit (#107)
- `/bzdemo atlases`: an Atlases page that browses every atlas the client lists (`C_Texture.GetAtlasElements`) with a filter, paging, click-to-print of the `icon-[atlas:...]` class and a Copy names box (#107)
- `docs/icons.md`: a short list of icon classes used in the demo (#107)

## [0.5.0] - 2026-12-29

### Added

- `Blazon.Scroll(parent, classes, opts)`: a scrollable area with a content Box, mouse-wheel scrolling and a thin scroll bar that hides while the content fits (`SetContentHeight`, `GetScroll`, `SetScroll`, `ScrollBy`, `GetScrollRange`)
- `Blazon.Icon(parent, classes, opts)`: a picture in a styled frame (`SetTexture`, `SetTexCoord`, `SetDesaturated`); the picture stays inside the border when `SetClasses` changes it

### Fixed

- demo: captions are left-aligned, so two side by side (colour pairs) no longer overlap

## [0.4.0] - 2026-12-29

### Added

- `group-focus:` and `group-active:`: a child follows its group's focus and pressed state
- `group` and `group-hover:`: a child restyles while its nearest `group` ancestor is hovered
- `first:` and `last:` variants for the children of a flex container
- `focus:` variant, driven by `box:SetFocused(bool)` (priority between `hover:` and `active:`)
- Stacked variants such as `hover:disabled:bg-slate-500`: they apply when every named state is active and beat single-state classes
- `Blazon.Theme.Extend` with custom colours: add or override colours, flat or nested like `tailwind.config.js` (#8)
- `Theme.Extend` also takes `spacing`, `borderRadius` and `fontSize`, e.g. `p-gutter`, `rounded-card`, `text-hero` (#8)

### Fixed

- demo: long captions wrap inside the window instead of running past its edge

## [0.3.0] - 2026-12-26

### Added

- WoW colour palette: `class-*`, `item-*`, `power-*` and `coin-*` colours for every colour class, e.g. `bg-class-warrior`, `text-item-epic`

## [0.3.0] - 2026-12-26

### Added

- rounded corners for `rounded-*`: stepped strips of colour textures, no bundled assets, radius capped at 8px (#3)

## [0.2.0] - 2026-12-25

### Added

- space-x and space-y (#38)
- margins on absolute elements (#36)
- margins in flex, including auto margins (#35)

### Changed

- Update Config.lua
- update CHANGELOG for v0.1.0
- update CHANGELOG for v0.1.0

## [0.1.0] - 2026-12-25

### Added

- space-x and space-y (#38)
- margins on absolute elements (#36)
- margins in flex, including auto margins (#35)
- release scripts and helpers (#24) (#27)
- TailwindLUA, Tailwind CSS utility classes for WoW addon frames (#1)

### Changed

- update CHANGELOG for v0.1.0
- release guide and CurseForge page (#26) (#28)
- emblem and wordmark header, logo background colour (#23)
- add the Blazon logo to the site and README (#22)
- note that publish-local resets the DEMO flag (#21)
- rename TailwindLUA to Blazon (#20)
- keep the glossary and research notes off the site (#19)
- build and deploy the docs site with GitHub Actions (#18)
- rename the addon folder and TOC to tailwind-lua (#17)
- Jekyll documentation site for GitHub Pages (#16)
- initial commit (LICENSE, README stub)
