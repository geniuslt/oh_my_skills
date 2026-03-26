# Game Client Architecture Design Reference Guide

This file is a reference for the `oms-discovery-architecture` Skill, loaded when the project is identified as a game client tech stack (Unity / Unreal / Godot, etc.).

---

## Subsystem Module Decomposition Template

The core of game architecture is a clear decomposition of **subsystems** with loosely coupled communication. Each subsystem is described in the following format:

```
## Subsystem: {SystemName} — {one-line responsibility}

### Responsibility Boundaries
- Responsible for: {list the functions this system manages}
- Not responsible for: {explicitly list functions that do not belong to this system, to avoid ambiguity}

### Public Interface
| Method/Property | Signature | Description |
|----------------|-----------|-------------|
| {MethodName} | {ReturnType} {Method}({Params}) | {purpose} |

### Events/Signals (outbound broadcast)
| Event Name | Parameters | Trigger Condition |
|------------|-----------|-------------------|
| {OnEventName} | {EventArgs} | {when it fires} |

### Dependencies
- Depends on: {list other systems this system calls}
- Depended on by: {list systems that depend on this system}
```

### Common Subsystem Decomposition Reference

| Subsystem | Typical Responsibilities | Communication Method |
|-----------|------------------------|---------------------|
| GameManager | Game state machine, flow control | Global singleton, event broadcast |
| UIManager | UI panel lifecycle, layer management | Message queue / Event bus |
| AudioManager | BGM, SFX playback and mixing | Direct call |
| InputManager | Input mapping and dispatching | Events / Delegates |
| NetworkManager | Server communication, protocol serialization | Callbacks / Coroutines |
| DataManager | Config table loading, runtime data caching | Direct call |
| ResourceManager | Resource loading / unloading / pooling | Async callbacks |

---

## Data Storage and Configuration Tables

### Configuration Data (designer-maintained tables)

Suitable for storing level configurations, item attributes, skill parameters, and other static data maintained by game designers.

#### ScriptableObject Approach (Unity)

```
## Config Table: {ConfigName}Config — {purpose}

| Field | Type | Description | Example Value |
|-------|------|-------------|---------------|
| id | int | Unique identifier | 1001 |
| {field} | {type} | {description} | {example} |

### Usage
- Create Asset in the editor, edit directly in Inspector
- Access at runtime through DataManager
```

#### JSON / CSV Configuration Table Approach

```
## Config Table: {table_name}.json — {purpose}

Structure example:
[
  {
    "id": 1001,
    "name": "Iron Sword",
    "atk": 15,
    "rarity": "common"
  }
]

### Field Definitions
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| id | int | Yes | Unique ID |
| {field} | {type} | {Yes/No} | {description} |
```

### Runtime Data (player save data)

Suitable for storing player progress, inventory items, settings preferences, and other dynamic data that needs persistence.

| Option | Use Case | Pros & Cons |
|--------|----------|-------------|
| PlayerPrefs | Simple settings (volume, language) | Simple but insecure, not suitable for large amounts of data |
| JSON Serialization | Medium complexity save data | Flexible, but requires manual file I/O management |
| SQLite | Complex query needs (e.g., inventory filtering) | Efficient queries, but adds a dependency |
| Cloud Save | Cross-device sync | Requires server-side support |

---

## Architecture Pattern Reference

### Manager Singleton Pattern (most common)

```
GameManager (Global Entry Point)
  ├── UIManager — UI panel stack management
  ├── DataManager — Config table loading and caching
  ├── AudioManager — Audio playback
  ├── NetworkManager — Network communication
  └── SceneManager — Scene loading and transitions

Managers communicate via Event Bus for loose coupling
```

Use case: Small to medium projects where the team is familiar with the Manager pattern.
Note: Avoid circular dependencies between Managers; decouple via Event Bus.

### MVC / MVP Pattern

```
Model (Data Layer)
  ├── PlayerData — Player runtime data
  └── ConfigData — Config table static data

View (Presentation Layer)
  ├── UIView — UI interfaces
  └── SceneView — Scene visuals

Controller / Presenter (Logic Layer)
  ├── BattleController — Combat logic
  └── InventoryPresenter — Inventory logic
```

Use case: Medium to large projects requiring clear data/presentation separation.

### ECS Pattern (Unity DOTS)

```
Entity: Pure ID, no logic
Component: Pure data (struct), no methods
System: Pure logic, batch-processes Components of the same type

Example:
  Entity: Enemy_001
  Components: Position, Health, MoveSpeed, AITarget
  Systems: MovementSystem, DamageSystem, AISystem
```

Use case: High-performance processing of large numbers of similar entities (e.g., bullet hell, RTS units).

---

## Scene Management Reference

### Scene Transition Strategies

| Strategy | Description | Use Case |
|----------|-------------|----------|
| Single Scene + Additive | Main scene persists, feature scenes loaded additively | UI-intensive games |
| Scene Switch + Loading | Fully unload old scene, load new scene | Level-based games |
| Scene Partitioning + Streaming | Dynamically load/unload by region | Open world |

### Resource Lifecycle

```
Preload → Active → Pool → Unload

Principles:
- Place frequently used resources in an Object Pool to avoid frequent Instantiate/Destroy
- Load infrequently used large resources asynchronously via Addressables, release reference count when done
- On scene transitions, use reference counting to decide whether to unload
```
