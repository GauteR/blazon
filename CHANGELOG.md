# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Design tokens: Tailwind v3 palette subset, 4px spacing scale, radii, font sizes.
- Class-string parser with `hover:`, `disabled:` and `active:` variants and unknown-class reporting.
- `Style.Resolve`: merge parsed classes with hover, active and disabled state (disabled over active over hover).
- `Apply`: applies width, height, background, border and text style to frames (BackdropTemplate with texture fallback); defers protected frames in combat.
- `Layout.Compute`: pure flex maths (direction, gap, justify, items incl. stretch, padding, auto size). `box:Add(child)` / `box:Relayout()` apply it to frames.
- `Panel` and `Window` presets (title bar, close button, drag, Escape).
- `Box`, `Text` and `Button` widgets (not created when `Config.ENABLED` is false).
- Short global alias `TW` for `TailwindLUA`, set only when the name is free.
