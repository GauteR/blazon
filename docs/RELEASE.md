# Releasing Blazon

Local packaging uses [BigWigsMods/packager](https://github.com/BigWigsMods/packager) (`.release/release.sh`, pinned **v2.7.0**, Unlicense). Releases to CurseForge are handled by tags on GitHub: the CurseForge GitHub webhook packages and uploads from the pushed release tag. The scripts never upload to CurseForge and hold no token.

## Prerequisites

- `bash` (Git Bash on Windows, not the WSL launcher) and `git`
- `lua` on PATH (tests and the changelog step; needed even with `--skip-tests`)
- `zip` on PATH (or Python as fallback for a real ZIP)
- `gh`, authenticated (`gh auth login`), for the GitHub Release step of a real release
- Run releases from the **primary checkout**, not a linked worktree (the packager needs a `.git` directory)

## One-time setup

Already done for this repository:

1. The CurseForge project exists (project ID `1903641`).
2. The CurseForge GitHub webhook is set up on the repository. The key lives only in the webhook setup, never in this repository.
3. [`blazon/blazon.toc`](../blazon/blazon.toc) carries `## X-Curse-Project-ID: 1903641`.

There is no Wago project; CurseForge and the GitHub Release are the only channels.

## Release

```bash
./scripts/release.sh --dry-run     # tests + local zip, no commit/tag/push/gh
./scripts/release.sh               # tests, CHANGELOG, tag v<VERSION>, push tag, GitHub Release
```

On Windows without Git Bash, `scripts/release.ps1` takes `-DryRun`.

Bump `VERSION` in `blazon/Config.lua` first (keep it on its own line). A real release:

1. runs every `tests/test_*.lua`
2. updates `CHANGELOG.md` and commits it if changed. Hand-written entries under `## [Unreleased]` become the section for the new version; when `[Unreleased]` is empty the section is generated from conventional commits since the previous `v*` tag
3. creates the annotated tag `v<VERSION>` on HEAD if missing and pushes it to `origin`
4. builds the zip (`.pkgmeta`: `package-as: blazon`)
5. creates a GitHub Release with the changelog notes and the zip

The pushed tag triggers the CurseForge webhook. `CHANGELOG.md` and `.pkgmeta` are read on the tagged commit, so the changelog commit comes before the tag. A dry-run writes `CHANGELOG.md` but commits nothing; discard the change with `git checkout -- CHANGELOG.md`.

## Local install

```bash
./scripts/publish-local.sh         # or scripts/publish-local.ps1
```

Set the Forever AddOns folder with `--destination`, `BLAZON_FOREVER_ADDONS`, or `scripts/forever-addons.path` (copy from `forever-addons.path.example`). Then `/reload` in game.
