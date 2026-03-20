# Changelog

本文件记录 `oh_my_skills` 已经对外可感知的关键变化，用于帮助回访用户、贡献者和潜在采用者快速理解仓库近阶段发生了什么。

[README](README.md) · [ROADMAP](ROADMAP.md)

当前仓库尚未采用正式语义化版本发布节奏，因此首版采用“当前阶段 / 关键公开变化”的组织方式。未来如形成稳定发布周期，可再补充 `Release notes` 目录或按版本拆分。

## Current Phase

### Added

- 新增 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`、`CONTRIBUTING.md`，补齐公开仓库的基础社区健康文件。
- 新增端到端示例文档 [docs/examples/reading-list-walkthrough.md](docs/examples/reading-list-walkthrough.md)，帮助首次访问者理解一人项目主链路。
- 新增 [ROADMAP.md](ROADMAP.md) 与 [CHANGELOG.md](CHANGELOG.md) 作为持续维护与版本叙事入口。

### Changed

- 重构 [README.md](README.md)，补齐项目定位、Quick Start、Example、Support 等首访主路径。
- 为仓库补上基础 GitHub Actions CI，自动执行 Unix-like 主链路 smoke，并接入 non-blocking 的 Windows runner 信号。

### Fixed

- 修复 `test.sh` 在 bash 3.2 环境下的兼容性问题，恢复 Unix-like 的 `install.sh -> test.sh` 最短验证链路。

### Docs

- 补充安装复现方案、验证报告、问题清单、发布前 smoke checklist 与发布验收标准。
- 明确 `Roadmap`、`Changelog`、`Release notes` 三类叙事资产的职责边界，为后续版本治理留出结构。

## Known Limits

- Windows + PowerShell 的最终发布前补验证据仍需在目标环境补齐。
- 当前 `Changelog` 仅记录关键公开变化，不逐条展开内部任务流转。

## Future Release Notes

- 如后续形成稳定发布节奏，建议使用 `docs/releases/<release-id>.md` 保存单次发布摘要。
- 在正式发布说明落地前，本文件继续承担“阶段性公开变化索引”的职责。
