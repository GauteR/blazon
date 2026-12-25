# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.1.0] - 2026-12-25

### Changed
- **Renamed to Blazon** (was TailwindLUA) to avoid the Tailwind trademark. The addon folder and TOC are now `blazon` (was `tailwind-lua`), the Lua global is `Blazon` (was `TailwindLUA`), the short alias is `BZ` (was `TW`), the per-frame table is `frame.bz` (was `frame.tw`) and the demo command is `/bzdemo` (was `/twdemo`).

### Added
- `space-x-*` and `space-y-*` in flex containers, also negative and arbitrary values (#4).
- Margins on absolute elements: a margin is added to the inset of the edge in use (#4).
- Margins: `m-*`, `mx/my/mt/mr/mb/ml-*` with negative and arbitrary values, and auto margins (`ml-auto`, `mx-auto`) in flex layouts (#4).
- `docs/RELEASE.md` and `docs/CURSEFORGE.md` (CurseForge project page text), and the CurseForge project ID in the TOC.
- Release scripts: `scripts/release.sh` and `release.ps1` (tests, changelog from `[Unreleased]`, annotated tag, GitHub Release; CurseForge packages from the tag via webhook) with the vendored BigWigs packager. `--dry-run` builds the zip only.
- Documentation site: the `docs/` folder is a Jekyll site (just-the-docs theme, MIT) with a home page, getting started, classes, Tailwind coverage, glossary and research pages.
- The `/bzdemo` window (with `Config.DEMO = true`) is now a kitchen sink with six pages: colours, buttons and states, layout, text, position and layers, contrast. `/bzdemo <page>` opens a page.
- The full Tailwind v3 colour palette (22 families, 50-950). The demo shows six of them and a text sample with a visible shadow.
- `Contrast` module (WCAG ratio) and a `Config.STRICT` chat warning for text/background pairs below AA (4.5:1, or 3:1 from 24px), reported once per classes and colours; translucent colours are not judged.
- Design tokens: Tailwind v3 palette subset, 4px spacing scale, radii, font sizes.
- Class-string parser with `hover:`, `disabled:` and `active:` variants and unknown-class reporting.
- `Style.Resolve`: merge parsed classes with hover, active and disabled state (disabled over active over hover).
- `Apply`: applies width, height, background, border and text style to frames (BackdropTemplate with texture fallback); defers protected frames in combat.
- `Layout.Compute`: pure flex maths (direction, gap, justify, items incl. stretch, padding, auto size). `box:Add(child)` / `box:Relayout()` apply it to frames.
- `Panel` and `Window` presets (title bar, close button, drag, Escape).
- `Box`, `Text` and `Button` widgets (not created when `Config.ENABLED` is false).
- Short global alias `BZ` for `Blazon`, set only when the name is free.
- Text classes: `text-left/center/right`, `align-top/middle/bottom`, `leading-*`, `truncate`, `whitespace-*`, `line-clamp-N`, `text-shadow-*`, `uppercase`/`lowercase`/`capitalize`. `BZ.Text` takes `w-*`/`h-*` and has `SetClasses`.
- `Case.Transform`: escape-safe case transforms for ASCII and Latin-1 (incl. Nordic letters), independent of `string.upper`.
- Valid Tailwind that WoW cannot do (font weights, `italic`, `tracking-*`, `font-mono`) is reported as unsupported with a reason.
- Text styles restore the client's own values when a class (e.g. a `hover:` colour) goes away.
- Arbitrary values: `w-[13px]`, `p-[0.5rem]`, `bg-[#1e293b]/50`, `text-[18px]`, `leading-[1.4]`, `font-[Fonts/ARIALN.TTF]` and more (px/rem lengths, hex/rgb colours).
- Positioning and layers by class: `absolute`, `top-*`/`right-*`/`bottom-*`/`left-*`/`inset-*` (negative and arbitrary values), `inset-0 m-auto` centring, `z-N` frame level and `z-[high]` strata. Absolute children are out of the flex flow. The `Window` preset and the demo are built on classes only.
- Behaviour classes: `hidden`/`block`/`invisible`, `opacity-N`, `pointer-events-none/auto`, `overflow-hidden/visible`. Hidden children take no space in a flex container.
