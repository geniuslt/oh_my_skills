# Project Directory Structure Reference

> This file shows the **recommended directory layouts** for oh_my_skills Agent scaffolding across different project types.
> The Agent directories (`.agents/` + `docs/master/`) have a fixed structure; business code directories vary by tech stack.

---

## Common Agent Collaboration Layer (Required for All Projects)

```
.agents/
  profiles/                     # Role Profiles (flat structure)
    orchestrator.md             # The only role auto-generated during init
  memory/
    inbox/                      # Task briefing dispatch area
    logs/                       # Delivery logs
    archive/                    # Sprint archive area

docs/
  master/
    TASK_BOARD.md               # Task Board (SSOT)
```

---

## Frontend Projects (Next.js / Nuxt / Vite)

```
{PROJECT_NAME}/
├── .agents/                    # Agent collaboration layer (see above)
├── docs/
│   ├── master/
│   │   └── TASK_BOARD.md
│   ├── 0_discovery/            # Research documents (created as needed)
│   └── 1_prd/                  # Product documents (created as needed)
├── src/
│   ├── components/             # Common components
│   ├── pages/ or app/          # Pages / Routes
│   ├── stores/ or composables/ # State management
│   ├── services/               # API call layer
│   ├── types/                  # TypeScript type definitions
│   └── utils/                  # Utility functions
├── public/                     # Static assets
├── tests/                      # Test code
├── .gitignore
├── package.json
├── tsconfig.json
└── README.md
```

---

## Backend Projects (Nest.js / FastAPI / Go)

```
{PROJECT_NAME}/
├── .agents/                    # Agent collaboration layer
├── docs/
│   ├── master/
│   │   └── TASK_BOARD.md
│   └── specs/                  # API interface specifications
├── src/
│   ├── modules/                # Business modules (organized by domain)
│   ├── common/                 # Common middleware / interceptors / pipes
│   ├── config/                 # Configuration management
│   └── database/               # Database Migration / Seed
├── tests/
├── .env.example                # Environment variable template (do not commit .env)
├── .gitignore
└── README.md
```

---

## Full-Stack Projects (Monorepo)

```
{PROJECT_NAME}/
├── .agents/                    # Agent collaboration layer
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── apps/
│   ├── web/                    # Frontend application
│   └── api/                    # Backend service
├── packages/
│   ├── shared/                 # Shared types / utilities
│   └── ui/                     # Shared UI component library
├── .gitignore
├── package.json                # Workspace root configuration
├── turbo.json or pnpm-workspace.yaml
└── README.md
```

---

## Mobile Projects (Flutter / iOS)

```
{PROJECT_NAME}/
├── .agents/                    # Agent collaboration layer
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── lib/                        # Flutter: Dart business code
│   ├── features/               # Organized by feature module
│   ├── core/                   # Core layer (network, storage, routing)
│   └── shared/                 # Shared Widgets / utilities
├── test/                       # Test code
├── assets/                     # Resource files
├── pubspec.yaml                # Flutter dependencies
├── .gitignore
└── README.md
```

---

## Supabase Full-Stack Projects

```
{PROJECT_NAME}/
├── .agents/                    # Agent collaboration layer
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── src/                        # Frontend code
├── supabase/
│   ├── functions/              # Edge Functions
│   │   └── _shared/            # Common modules (CORS, auth)
│   ├── migrations/             # Database Migrations
│   └── seed.sql                # Seed data
├── .gitignore
└── README.md
```
