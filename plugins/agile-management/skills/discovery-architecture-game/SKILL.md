---
name: oms-discovery-architecture-game
description: Takes over from the PRD to perform architecture design for game client projects, producing subsystem module partitioning, configuration data structures, resource management strategies, and technical task breakdown. Applicable to game engine stacks such as Unity/C#, Unreal/C++, Godot/GDScript. This Skill should be used when users mention game architecture design, subsystem partitioning, configuration table design, resource management, object pooling, event bus, or when the project contains game engine signal files such as .csproj/.sln/ProjectSettings/project.godot. Even if the user simply says "help me design the architecture," this Skill should be activated as long as the project is a game client project.
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/2_architecture/*", "*.csproj", "*.sln", "ProjectSettings/**", "project.godot", "*.uproject"]
---

# Skill: oms-discovery-architecture-game (Game Client Architecture Design)

After the PM completes the PRD, the Architect leads the technical architecture design for game client projects. Outputs include subsystem module partitioning, configuration data structures, resource management strategies, and technical task breakdown.

All design decisions must include rationale (why choose A over B) to facilitate team retrospection. Do not impose Web backend architecture (such as SQL table creation, REST API) on purely client-side projects.

---

## Execution Mode

> This Skill is an interactive workflow. Points marked with `CHECKPOINT` must pause and wait for user confirmation.
> Once the architecture specification output is complete, execution must stop immediately. Automatically starting to write business code is strictly prohibited.

---

## Execution Steps

### Step 1: Load Product Context

**Role Context (Optional)**: If `.agents/profiles/architect.md` exists, read it; otherwise, begin directly from the Architect's perspective.

1. Thoroughly read the latest PRD under `docs/1_prd/`, extracting:
   - Core gameplay systems and interaction flows
   - Data flow directions (designer config tables → runtime state → player save data)
   - Non-functional requirements (target frame rate, memory budget, target platforms)
2. Review `docs/master/TASK_BOARD.md` to understand the PM's rough WBS

### Step 2: Detect Tech Stack and Confirm Selections

Scan project signal files to identify the technology foundation:

| Signal File | Tech Stack | Further Verification |
|-------------|------------|---------------------|
| `*.csproj` + `ProjectSettings/` | Unity | Check URP/HDRP, Addressables, Input System |
| `*.uproject` | Unreal Engine | Check C++ / Blueprint ratio |
| `project.godot` | Godot | Check GDScript / C# mode |

Based on detection results, propose **well-reasoned selection recommendations** (rather than open-ended questions):

- **Architecture Pattern**: Manager Singleton vs MVC/MVP vs ECS, with rationale (e.g., "A mid-sized card game suits the Manager pattern; ECS's learning cost is not worthwhile")
- **Config Table Approach**: ScriptableObject vs JSON/CSV, with analysis of designer editing experience
- **Resource Management**: Addressables vs Resources, with considerations for hot updates and memory control
- **Communication Method**: Event bus vs direct references, with decoupling requirements analysis

**`CHECKPOINT` — Present tech stack detection results and selection recommendations, wait for user confirmation.**

### Step 3: Subsystem Module Partitioning and Architecture Design

#### 3.1 Subsystem Definition

Output each subsystem in the following format:

```
## Subsystem: {SystemName} — {one-line responsibility}

### Responsibility Boundaries
- Responsible for: {list functions managed by this system}
- Not responsible for: {explicitly list functions not belonging to this system to avoid ambiguity}

### Public Interface
| Method/Property | Signature | Description |
|-----------------|-----------|-------------|
| {MethodName} | {ReturnType} {Method}({Params}) | {purpose} |

### Events/Signals (Outbound Broadcasts)
| Event Name | Parameters | Trigger Condition |
|------------|------------|-------------------|
| {OnEventName} | {EventArgs} | {when triggered} |

### Dependencies
- Depends on: {list other systems this system needs to call}
- Depended on by: {list other systems that depend on this system}
```

**Common Subsystem Reference:**

| Subsystem | Typical Responsibilities | Communication Method |
|-----------|------------------------|---------------------|
| GameManager | Game state machine, flow control | Global singleton, event broadcast |
| UIManager | UI panel lifecycle, layer management | Message queue / Event bus |
| AudioManager | BGM, SFX playback and mixing | Direct call |
| InputManager | Input mapping and dispatch | Events/delegates |
| NetworkManager | Server communication, protocol serialization | Callbacks/coroutines |
| DataManager | Config table loading, runtime data caching | Direct call |
| ResourceManager | Resource loading/unloading/cache pooling | Async callbacks |

#### 3.2 Architecture Pattern Output

Based on Step 2 selections, output the corresponding architecture skeleton:

**Manager Singleton Pattern (Most Common):**
```
GameManager (Global Entry Point)
  ├── UIManager — UI panel stack management
  ├── DataManager — Config table loading and caching
  ├── AudioManager — Audio playback
  ├── NetworkManager — Network communication
  └── SceneManager — Scene loading and switching

Managers communicate via Event Bus for loose coupling
```

**Subsystem Design Principles:**
- Circular dependencies between subsystems are prohibited; use Event Bus for loose coupling communication
- Frequently used objects (bullets, VFX, UI elements) must use Object Pool to avoid frequent Instantiate/Destroy
- Resource lifecycle: Preload → In Use → Cache Pool → Unload, managed via reference counting
- Config table approach must consider designer editing experience (Inspector WYSIWYG / visual editor)

**`CHECKPOINT` — Present subsystem partitioning and architecture skeleton, wait for user confirmation.**

### Step 4: Config Data Structures and Storage Strategy

#### 4.1 Configuration Data (Designer-Authored Tables)

Output config table definitions based on the selected approach:

**ScriptableObject Approach (Unity):**
```
## Config Table: {ConfigName}Config — {purpose}

| Field | Type | Description | Example Value |
|-------|------|-------------|---------------|
| id | int | Unique identifier | 1001 |
| {field} | {type} | {description} | {example} |

### Usage
- Create Assets in the editor, edit directly in Inspector
- Access at runtime through DataManager
```

**JSON / CSV Config Table Approach:**
```
## Config Table: {table_name}.json — {purpose}

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | int | Yes | Unique ID |
| {field} | {type} | {Yes/No} | {description} |
```

#### 4.2 Runtime Data (Player Save Data)

| Approach | Applicable Scenario | Pros and Cons |
|----------|---------------------|---------------|
| PlayerPrefs | Simple settings (volume, language) | Simple but insecure, not suitable for large data |
| JSON Serialization | Medium complexity saves | Flexible, but requires manual file I/O management |
| SQLite | Complex query needs (e.g., inventory filtering) | Efficient queries, but adds dependency |
| Cloud Save | Cross-device synchronization | Requires server-side support |

#### 4.3 Scene Management Strategy

| Strategy | Description | Applicable To |
|----------|-------------|---------------|
| Single Scene + Additive | Main scene persists, feature scenes loaded additively | UI-intensive games |
| Scene Switching + Loading | Fully unload old scene, load new scene | Level-based games |
| Scene Partitioning + Streaming | Dynamically load/unload by area | Open world |

**`CHECKPOINT` — Present config table structures and storage strategy, wait for user confirmation.**

### Step 5: Archiving and Task Breakdown

1. **Save architecture document** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **Refine TASK_BOARD** → Add infrastructure tasks (framework initialization, Manager skeletons, config table toolchain), detail dependency relationships, flag technical risks

Incremental rule: Modify existing files by appending/merging; full overwrite is prohibited.

### Step 6: Hand Off to Development (Hard Stop)

```
Architecture and technical contracts have been finalized and documented.
Reference path: docs/2_architecture/

[Phase Completion Lock] The technical design phase has ended. Automatically starting to write business code is prohibited.
Next step: Open a new AI conversation and invoke oms-orch-dispatch to begin contract-based programming.
```

---

## Few-Shot Examples

### Do

```
Step 2: Selection Recommendations
- Architecture Pattern: Manager Singleton (team is familiar with it, a mid-sized card game doesn't need ECS performance advantages), rather than ECS (high learning cost, unsuitable for small teams)
- Config Tables: ScriptableObject (designers edit directly in Inspector, WYSIWYG), rather than Excel→JSON (designers need extra toolchain, fragmented editing experience)
- Resource Management: Addressables (supports hot updates + on-demand loading), rather than Resources (doesn't support unloading, memory management is difficult)

Step 3: Subsystem Fragment
BattleManager: Battle state machine, turn logic, damage calculation
  - Depends on: DataManager (reads skill config tables), AudioManager (plays sound effects)
  - Depended on by: UIManager (battle UI binding)
  - Events: OnBattleEnd(BattleResult) → Notifies GameManager for flow switching
```

### Don't

```
Error: Designed PostgreSQL database and REST API for a pure client-side game
Reason: Pure client-side games should focus on subsystem partitioning + config table structures + resource management

Error: Config table approach only said "use JSON" without discussing designer editing experience
Reason: Config table approach must consider the designer's workflow (Inspector editing vs Excel export vs custom editor)
```
