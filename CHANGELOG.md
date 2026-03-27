# Changelog

This file records key externally visible changes in `oh_my_skills`, helping returning users, contributors, and potential adopters quickly understand what has happened in the repository recently.

[README](README.md) · [ROADMAP](ROADMAP.md)

The repository has not yet adopted a formal semantic versioning release cadence, so the initial version is organized by "current phase / key public changes." If a stable release cycle is established in the future, a `Release notes` directory or per-version breakdown may be added.

## Current Phase

### Added

- Added `LICENSE`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, and `CONTRIBUTING.md`, completing the baseline community health files for the public repository.
- Added end-to-end example documentation [docs/examples/reading-list-walkthrough.md](docs/examples/reading-list-walkthrough.md) to help first-time visitors understand the solo-project main workflow.
- Added [ROADMAP.md](ROADMAP.md) and [CHANGELOG.md](CHANGELOG.md) as entry points for ongoing maintenance and version narrative.

### Changed

- Restructured [README.md](README.md), adding project positioning, Quick Start, Example, Support, and other primary paths for first-time visitors.
- Added basic GitHub Actions CI for the repository, automatically running Unix-like main-path smoke tests with a non-blocking Windows runner signal.

### Fixed

- Fixed compatibility issues with `test.sh` in bash 3.2 environments, restoring the shortest verification path of `install.sh -> test.sh` on Unix-like systems.

### Docs

- Added installation reproduction guides, verification reports, issue checklists, pre-release smoke checklists, and release acceptance criteria.
- Clarified the responsibility boundaries between `Roadmap`, `Changelog`, and `Release notes` as three types of narrative assets, leaving room for future version governance.

## Known Limits

- Final pre-release verification evidence for Windows + PowerShell still needs to be completed in the target environment.
- The current `Changelog` only records key public changes and does not expand on internal task workflows.

## Future Release Notes

- If a stable release cadence is established in the future, it is recommended to use `docs/releases/<release-id>.md` for individual release summaries.
- Until formal release notes are in place, this file continues to serve as the "phased public change index."
