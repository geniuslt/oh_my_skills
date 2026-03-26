# Non-Interactive Scaffold Command Quick Reference

> This file is a reference guide for `oms-orch-init`, summarizing non-interactive initialization commands for mainstream frameworks.
> The Agent consults this file during Step 2, selecting the corresponding command based on the user-specified tech stack.

---

## Frontend Frameworks

### Next.js (React)

```bash
npx create-next-app@latest {project-name} --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-{npm|pnpm|yarn}
```

**Key parameter notes**:
- `--app`: Use App Router (recommended for Next.js 13+)
- `--src-dir`: Place code under `src/` directory, separated from config files
- `--import-alias "@/*"`: Unified path alias

### Vue 3 (Vite)

```bash
npm create vue@latest {project-name} -- --typescript --jsx --router --pinia --eslint --prettier
```

**Key parameter notes**:
- `--typescript`: Enable TypeScript support
- `--router`: Integrate Vue Router
- `--pinia`: Integrate Pinia state management

### Nuxt 3

```bash
npx nuxi@latest init {project-name} --package-manager {npm|pnpm|yarn}
```

### Svelte (SvelteKit)

```bash
npx sv create {project-name} --template minimal --types ts
```

### Angular

```bash
npx @angular/cli@latest new {project-name} --style=scss --routing --ssr=false --skip-git
```

---

## Backend Frameworks

### Node.js (Express + TypeScript)

```bash
mkdir {project-name} && cd {project-name}
npm init -y
npm install express
npm install -D typescript @types/express @types/node ts-node nodemon
npx tsc --init --rootDir src --outDir dist --strict --esModuleInterop
```

### Nest.js

```bash
npx @nestjs/cli@latest new {project-name} --package-manager {npm|pnpm|yarn} --strict
```

### Go (Gin)

```bash
mkdir {project-name} && cd {project-name}
go mod init {module-path}
go get -u github.com/gin-gonic/gin
```

### Python (FastAPI)

```bash
mkdir {project-name} && cd {project-name}
python -m venv .venv
pip install fastapi uvicorn[standard]
```

### Spring Boot (Java/Kotlin)

```bash
# Using Spring Initializr CLI
curl https://start.spring.io/starter.zip \
  -d type=gradle-project \
  -d language=kotlin \
  -d dependencies=web,data-jpa,security \
  -d name={project-name} \
  -o {project-name}.zip && unzip {project-name}.zip -d {project-name}
```

---

## Mobile Frameworks

### Flutter

```bash
flutter create {project-name} --org com.example --platforms ios,android --template app
```

### React Native (Expo)

```bash
npx create-expo-app@latest {project-name} --template blank-typescript
```

---

## Full-Stack Frameworks

### T3 Stack (Next.js + tRPC + Prisma + Tailwind)

```bash
npx create-t3-app@latest {project-name} --CI
```

### Supabase + Next.js

```bash
npx create-next-app@latest {project-name} --typescript --tailwind --eslint --app --src-dir --import-alias "@/*"
cd {project-name}
npm install @supabase/supabase-js @supabase/ssr
npx supabase init
```

---

## General Notes

1. **All commands must be non-interactive**, meaning they won't pop up questionnaires that block the Agent
2. If a framework's CLI doesn't provide complete non-interactive parameters, use `--yes` or `--default` to skip
3. After command execution, the exit code must be checked; failures should be reported to the user rather than silently continuing
4. Prefer the user-specified package manager (npm/pnpm/yarn); if not specified, ask the user
