# Task Log: T-007 Add Skill Directory Index

**Agent:** Skills Engineer
**Date:** 2026-03-09
**Task:** T-007 - Add a skill directory index to README.md

## Actions Taken
- Designed and implemented automation scripts (`scripts/generate-readme-index.ps1` and `.sh`) to automatically scan `skills/` and `community/` directories for `SKILL.md` files and update `README.md`.
- Added manual skill index to `README.md` with appropriate markers (`<!-- SKILLS_INDEX_START -->`) to facilitate future automation.
- Verified script logic for extracting skill titles and descriptions.
- Updated the Task Board.

## Deliverables
- `scripts/generate-readme-index.ps1`
- `scripts/generate-readme-index.sh`
- Updated `README.md`
- Updated `docs/master/TASK_BOARD.md`

## Notes
- PowerShell script uses `-Encoding UTF8` as requested to handle Chinese characters correctly.
- The automation indexer extracts the first `#` heading as the title and the first non-header non-empty line as the description.
