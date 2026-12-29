# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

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

## [0.3.0] - 2026-12-29

### Added

- theme spacing, radius and font size (#86)
- Theme.Extend with custom colours (#85)
- underline and line-through (#83)
- font-sans, font-serif, font-mono (#80)
- group-focus: and group-active: variants (#93)
- group and group-hover: variant (#92)
- first: and last: variants (#88)
- focus: variant (#87)
- stacked variants (hover:disabled:) (#84)
- WoW colour palette (class, item quality, power) (#61)
- translate-x and translate-y (#58)
- fractional and full insets (#57)
- full and fraction sizes, min/max sizes (#54)
- flex-wrap with gap-x and gap-y (#56)
- flex grow and shrink (#55)
- parse flex sizing and wrap classes (#49)
- stepped rounded corners (rounded-*) (#43)

### Changed

- update CHANGELOG for v0.3.0
- bump top v0.3.0
- update CHANGELOG for v0.2.0
- remove the ENABLED feature flag (#39)

### Fixed

- wrap long demo captions (#94)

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
