---
name: oms-discovery-architecture
description: Entry point and coordinator for system architecture design based on PRD requirements. Automatically detects the project tech stack and routes single-stack projects to the corresponding domain Skill (Web backend → oms-discovery-architecture-web, game client → oms-discovery-architecture-game, mobile app → oms-discovery-architecture-mobile). For multi-stack projects, it designs the overall system topology first, then invokes each domain Skill for in-depth design. This Skill should be used when the user mentions architecture design, technology selection, database modeling, API design, system module decomposition, interface contracts, technical design review, or when a technical design phase is needed after completing the PRD.
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/2_architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt", "pom.xml", "build.gradle", "pubspec.yaml", "Podfile", "*.csproj", "*.sln", "ProjectSettings/**", "project.godot", "*.uproject"]
---

# Skill: oms-discovery-architecture (System Architecture Design — Routing & Coordination)

This Skill is the **unified entry point** for architecture design. It is responsible for detecting the tech stack, designing the overall system topology, and delegating specific domain architecture design to specialized domain Skills.

- **Single-stack projects** (e.g., pure Web backend) → Route directly to the corresponding domain Skill
- **Multi-stack projects** (e.g., backend + mobile + admin panel) → Design the overall system topology first, then invoke each domain Skill one by one

---

## Execution Mode

> Steps marked with `CHECKPOINT` must pause and wait for user confirmation.
> This Skill only handles system topology and coordination — it does not directly output detailed domain-level architecture.

---

## Execution Steps

### Step 1: Load Product Context

**Role context (optional)**: If `.agents/profiles/architect.md` exists, read it; otherwise, start directly from the Architect perspective.

1. Read the latest PRD under `docs/1_prd/` thoroughly, extracting:
   - The platforms/services involved in the system (e.g., Web backend, mobile app, game client, admin panel)
   - Data flow and communication methods between platforms
   - Non-functional requirements (cross-platform consistency, deployment topology, security boundaries)
2. Browse `docs/master/TASK_BOARD.md` to understand the PM's rough WBS

### Step 2: Detect Tech Stack and Classify

Scan project signal files to identify **all** tech stacks involved:

| Signal File | Tech Stack Category | Corresponding Domain Skill |
|-------------|-------------------|---------------------------|
| `package.json` + `tsconfig.json` | Web Backend / Node.js | `oms-discovery-architecture-web` |
| `go.mod` | Go Backend | `oms-discovery-architecture-web` |
| `pom.xml` / `build.gradle` | Java Backend | `oms-discovery-architecture-web` |
| `requirements.txt` / `pyproject.toml` | Python Backend | `oms-discovery-architecture-web` |
| `pubspec.yaml` | Flutter Mobile | `oms-discovery-architecture-mobile` |
| `Podfile` / `Package.swift` | iOS Native | `oms-discovery-architecture-mobile` |
| `build.gradle.kts` + `android/` | Android Native | `oms-discovery-architecture-mobile` |
| `*.csproj` + `ProjectSettings/` | Unity Game | `oms-discovery-architecture-game` |
| `*.uproject` | Unreal Game | `oms-discovery-architecture-game` |
| `project.godot` | Godot Game | `oms-discovery-architecture-game` |

Determine project type:
- **Single-stack** → Only 1 tech stack category detected
- **Multi-stack** → 2+ tech stack categories detected

**`CHECKPOINT` — Display detection results, project classification (single-stack/multi-stack), and the list of domain Skills to be invoked. Wait for user confirmation.**

### Step 3: Route Execution

#### 3A. Single-Stack Project → Direct Routing

Inform the user that the corresponding domain Skill will take over, then invoke that Skill starting from Step 1.

Example output:
```
This project is a pure Web backend (Go + Gin). Architecture design will be handled by oms-discovery-architecture-web.
```

#### 3B. Multi-Stack Project → System Topology Design + Sequential Invocation

Design the cross-platform system topology first, then invoke each domain Skill one by one.

##### 3B.1 System Topology Design

Output the overall system architecture diagram, covering:

```
## System Topology

### Platform/Service List
| Platform | Tech Stack | Responsibilities | Domain Skill |
|----------|-----------|-----------------|-------------|
| API Server | Go + Gin | Core business logic, data persistence | architecture-web |
| Mobile App | Flutter | User-facing interaction, offline caching | architecture-mobile |
| Admin Panel | Next.js | Operations dashboard | architecture-web |

### Inter-Platform Communication Contracts
| Communication Pair | Protocol | Format | Authentication |
|--------------------|----------|--------|---------------|
| Mobile <-> API | HTTPS REST | JSON | JWT Bearer |
| Admin <-> API | HTTPS REST | JSON | JWT Bearer + RBAC |
| Game <-> API | WebSocket | Protobuf | Session Token |

### Shared Conventions
- Unified user ID format: UUID v4
- Unified time format: ISO 8601 (UTC)
- Unified error code system: {code, message, details}
- API versioning strategy: URL path versioning (/api/v1/)

### Deployment Topology
{Brief description of deployment approach and network boundaries}
```

**`CHECKPOINT` — Display the system topology design. Wait for user confirmation before invoking domain Skills one by one.**

##### 3B.2 Invoke Domain Skills Sequentially

Invoke each domain Skill in dependency order (typically backend first, then frontend/client). Each domain Skill independently completes its own Step 1–6 workflow.

Pass the system topology context when invoking, ensuring consistency across domain designs (e.g., API contract request/response aligned with mobile data entities).

### Step 4: Consolidation and Archival

After all domain Skills are complete:

1. Write the system topology to `docs/2_architecture/system_topology.md`
2. Confirm that each domain's `architecture.md` and `data_models.md` have been generated
3. Update `docs/master/TASK_BOARD.md` with cross-platform integration tasks and integration testing milestones

### Step 5: Hand Off to Development (Hard Stop)

```
System architecture and all domain technical contracts have been finalized and documented.
Reference path: docs/2_architecture/ and docs/specs/

[Phase Completion Lock] The technical design phase has ended. Do not automatically start writing business code.
Next step: Open a new AI conversation and invoke oms-orch-dispatch to begin contract-based programming.
```

---

## Few-Shot Examples

### Do — Multi-Stack Project

```
Step 2: Detection Results
- Backend: Go + Gin (go.mod)
- Mobile: Flutter (pubspec.yaml)
- Project type: Multi-stack (2 tech stacks)
- Will invoke: oms-discovery-architecture-web + oms-discovery-architecture-mobile

Step 3B.1: System Topology
  Mobile App (Flutter) <-REST/JSON-> API Server (Go + Gin) <-> PostgreSQL
  Shared conventions: UUID v4 user ID, ISO 8601 time, unified error codes
```

### Do — Single-Stack Project

```
Step 2: Detection Results
- Backend: Node.js + Nest (package.json)
- Project type: Single-stack
- Will invoke: oms-discovery-architecture-web

Step 3A: Routing
  This project is a pure Web backend. Handled by oms-discovery-architecture-web.
```

### Don't

```
Error: After detecting a multi-stack project, directly outputting full DB Schema and API contracts in the router
Reason: The router only handles system topology design; specific domain architecture is output by the corresponding domain Skill

Error: After detecting a single-stack project, still outputting a system topology diagram
Reason: Single-stack projects route directly to the domain Skill and do not need a system topology
```
