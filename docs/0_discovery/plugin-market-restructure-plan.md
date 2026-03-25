# Plugin Market Restructure Plan

## Goal

Restructure the repository so that Claude Code users can install skills via the plugin marketplace system, while preserving backward compatibility with the existing cross-platform install scripts.

## Target User Experience

```bash
# Step 1: Add the marketplace (one-time)
/plugin marketplace add geniuslt/oh_my_skills

# Step 2: Install plugins by category
/plugin install agile-management@oh-my-skills
/plugin install dev-practices@oh-my-skills
/plugin install tech-stacks@oh-my-skills
```

After installation, skills are available as `/oh-my-skills:conceive`, `/oh-my-skills:blueprint`, etc.

## Directory Structure: Current → Target

### Current

```
oh_my_skills/
├── skills/
│   ├── agile-management/
│   │   ├── discovery-conceive/
│   │   │   ├── SKILL.md
│   │   │   ├── references/
│   │   │   └── evals/
│   │   ├── discovery-conceive-workspace/   # eval artifacts
│   │   ├── discovery-blueprint/
│   │   └── ...
│   ├── dev-practices/
│   ├── scaffold/
│   └── tech-stacks/
├── install.sh
└── install.ps1
```

### Target

```
oh_my_skills/
├── .claude-plugin/
│   └── marketplace.json                    # NEW: marketplace registry
├── plugins/
│   ├── agile-management/                   # NEW: plugin container
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json
│   │   └── skills/
│   │       ├── discovery-conceive/
│   │       │   ├── SKILL.md
│   │       │   └── references/
│   │       ├── discovery-blueprint/
│   │       └── ...
│   ├── dev-practices/
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json
│   │   └── skills/
│   │       ├── coding-standards/
│   │       └── ...
│   └── tech-stacks/
│       ├── .claude-plugin/
│       │   └── plugin.json
│       └── skills/
│           ├── vue-element-plus/
│           └── ...
├── evals/                                   # Evaluation artifacts stay at repo root
│   ├── agile-management/
│   │   ├── discovery-conceive-workspace/
│   │   └── ...
│   └── ...
├── install.sh                               # UPDATED: read from plugins/ instead of skills/
├── install.ps1                              # UPDATED: same
└── README.md
```

## Key Decisions

### 1. Plugin Granularity: By Category (not by individual skill)

- **agile-management** — 11 skills as one plugin (they form a pipeline, usually used together)
- **dev-practices** — 4 skills as one plugin
- **tech-stacks** — 6 skills as one plugin
- **scaffold** — 1 skill, can merge into dev-practices or keep separate

Rationale: Too many individual plugins creates friction. Category-level grouping matches how users think about capabilities.

### 2. Evaluation Artifacts: Separate from Plugins

Workspace directories (`*-workspace/`) contain large transcript files and are not needed at runtime. Move them to a top-level `evals/` directory so they don't bloat plugin installs but remain accessible for transparency.

### 3. Install Scripts: Update Paths

`install.sh` and `install.ps1` currently scan `skills/`. Update to scan `plugins/*/skills/` instead. The flattening logic stays the same.

### 4. References: Stay with SKILL.md

Each skill's `references/` directory travels with the SKILL.md inside the plugin. This is required because SKILL.md references these files by relative path.

## Migration Steps

### Phase 1: Create Plugin Structure (non-breaking)

1. Create `plugins/` directory with three subdirectories
2. Create `.claude-plugin/marketplace.json` at repo root
3. Create `plugin.json` for each plugin category
4. Copy skill directories into `plugins/*/skills/` structure
5. Verify all relative paths in SKILL.md still work

### Phase 2: Move Eval Artifacts

1. Move `*-workspace/` directories from `skills/agile-management/` to `evals/agile-management/`
2. Update README links to point to new eval locations

### Phase 3: Update Install Scripts

1. Update `install.sh` to scan `plugins/*/skills/` instead of `skills/`
2. Update `install.ps1` similarly
3. Update `test.sh` / `test.ps1`

### Phase 4: Clean Up

1. Remove old `skills/` directory (now lives under `plugins/`)
2. Update all documentation references
3. Tag a release

## marketplace.json Template

```json
{
  "name": "oh-my-skills",
  "description": "Personal AI Agent Skills — write once, reuse everywhere",
  "plugins": [
    {
      "name": "agile-management",
      "description": "Complete agile product development pipeline: conceive → blueprint → architecture → sprint execution loop",
      "source": "./plugins/agile-management"
    },
    {
      "name": "dev-practices",
      "description": "Developer workflow skills: coding standards, git workflow, prompt engineering, session handoff",
      "source": "./plugins/dev-practices"
    },
    {
      "name": "tech-stacks",
      "description": "Technology stack best practices: Vue, Supabase, Unity, Flutter, iOS, WeChat Mini Program",
      "source": "./plugins/tech-stacks"
    }
  ]
}
```

## plugin.json Template (agile-management)

```json
{
  "name": "agile-management",
  "description": "Complete agile product development pipeline with eval-verified skills: idea conception, product blueprint, system architecture, task dispatch, verification, status reporting, and sprint management.",
  "version": "1.0.0",
  "author": {
    "name": "geniuslt"
  }
}
```

## Risk Assessment

| Risk | Mitigation |
|---|---|
| Breaking existing installs | Phase approach; old `skills/` kept until Phase 4 |
| Eval link breakage | Automated grep + fix for all workspace references |
| Plugin format changes | Claude Code plugin spec is stable; marketplace.json is simple JSON |
| CI/CD impact | Update CI workflow paths in Phase 3 |
