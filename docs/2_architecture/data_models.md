# `oh_my_skills` 核心数据 / 内容模型

> **状态:** Draft
> **负责人:** Architect
> **日期:** 2026-03-18
> **关联架构:** `docs/2_architecture/architecture.md`

---

## 1. Skill Unit

`Skill Unit` 是本仓库最重要的内容实体。

```text
Skill Unit
- metadata
  - name
  - description
  - globs / trigger hints
- instructions
  - SKILL.md 主体
- references
  - references/*
- assets
  - assets/*
- scripts
  - scripts/*
- tests
  - TEST_SCENARIOS.md
  - evals/*
- eval workspace
  - <skill-name>-workspace/*
```

**约束**
- `SKILL.md` 为必需项
- `TEST_SCENARIOS.md` 为正式验证推荐项；涉及质量升级时视为必需项
- 大型 Skill 应优先采用 Progressive Disclosure，将细节下沉到 `references/`

## 2. Distribution Target

`Distribution Target` 表示一种工具的安装 / 分发目标。

```text
Distribution Target
- tool_name
- source_rules_path
- source_skills_path
- target_global_dir
- merge_mode
- flatten_strategy
- artifact_output_dir
- supports_global_rules
- supports_skill_install
```

**说明**
- `merge_mode` 用于描述覆盖 / 合并 / 扁平化分发策略
- `flatten_strategy` 特别适用于 Claude Code 等需要扁平 Skill 目录的目标

## 3. Eval Artifact Set

`Eval Artifact Set` 表示一次 `Skill-Creator` 评估的工件集合。

```text
Eval Artifact Set
- eval prompts
- assertions
- run outputs
- timing.json
- grading.json
- benchmark.json
- benchmark.md
- feedback.json
- eval_assessment.md
- trigger eval results
```

**说明**
- 这是 `Level 2 Validation` 的主要输出对象
- 可存在于 `*-workspace/` 下的每次 `iteration-*` 中，也可聚合为最终评估结论

## 4. Release Readiness Snapshot

`Release Readiness Snapshot` 表示一次对外发布前的仓库状态快照。

```text
Release Readiness Snapshot
- community_health_files_status
- readme_path_status
- install_smoke_status
- static_validation_status
- skill_eval_status
- docs_navigation_status
- ci_status
- blockers
- warnings
- final_gate
```

**说明**
- `final_gate` 取值建议为 `READY` / `NOT_READY`
- 该模型服务于发布前验收，不替代单项测试结果

## 5. Change Set Classification

`Change Set Classification` 用于决定变更应触发哪一层验证。

```text
Change Set Classification
- docs_only
- install_pipeline
- skill_content
- release_candidate
```

**用途**
- 将变更类型映射到对应验证层
- 避免每次小改动都触发全部验证链，保持验证成本可控
