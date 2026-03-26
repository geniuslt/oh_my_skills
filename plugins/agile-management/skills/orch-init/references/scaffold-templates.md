# Multi-Framework Scaffold Command Templates

> This file contains **non-interactive** scaffold commands for mainstream frameworks, ensuring Agents won't block waiting for user input during execution.
> All commands include recommended default parameters, ready to use out of the box.

---

## Table of Contents

- [Next.js (React)](#nextjs-react)
- [Nuxt (Vue)](#nuxt-vue)
- [Angular](#angular)
- [SvelteKit](#sveltekit)
- [Vite (React / Vue / Vanilla)](#vite)
- [Nest.js (Node.js Backend)](#nestjs)
- [FastAPI (Python Backend)](#fastapi)
- [Flutter](#flutter)

---

## Next.js (React)

```bash
npx create-next-app@latest {PROJECT_NAME} \
  --typescript --tailwind --eslint --app --src-dir \
  --import-alias "@/*" --use-{PACKAGE_MANAGER}
```

**Key parameter notes**:
- `--app`: Use App Router (recommended for Next.js 14+)
- `--src-dir`: Place code under `src/`, separated from config files
- `--import-alias "@/*"`: Path alias to simplify deep imports

---

## Nuxt (Vue)

```bash
npx nuxi@latest init {PROJECT_NAME} --packageManager {PACKAGE_MANAGER} --gitInit
```

**Additional steps**:
```bash
cd {PROJECT_NAME}
# Install Element Plus (if admin panel UI is needed)
{PACKAGE_MANAGER} add element-plus @element-plus/icons-vue
# Install Tailwind
npx nuxi module add @nuxtjs/tailwindcss
```

---

## Angular

```bash
npx @angular/cli@latest new {PROJECT_NAME} \
  --routing --style=scss --ssr=false --skip-git=false \
  --package-manager={PACKAGE_MANAGER} --defaults
```

**Key parameter notes**:
- `--defaults`: Skip all interactive prompts, use defaults
- `--routing`: Auto-generate routing module
- `--ssr=false`: SSR disabled by default (enable as needed)

---

## SvelteKit

```bash
npx sv create {PROJECT_NAME} --template minimal --types ts
cd {PROJECT_NAME} && {PACKAGE_MANAGER} install
```

---

## Vite

```bash
# React + TypeScript
npm create vite@latest {PROJECT_NAME} -- --template react-ts

# Vue + TypeScript
npm create vite@latest {PROJECT_NAME} -- --template vue-ts

# Vanilla TypeScript
npm create vite@latest {PROJECT_NAME} -- --template vanilla-ts
```

**Additional steps** (common):
```bash
cd {PROJECT_NAME}
{PACKAGE_MANAGER} install
# Install Tailwind (optional)
{PACKAGE_MANAGER} add -D tailwindcss @tailwindcss/vite
```

---

## Nest.js

```bash
npx @nestjs/cli@latest new {PROJECT_NAME} \
  --package-manager {PACKAGE_MANAGER} --strict --skip-git
```

**Key parameter notes**:
- `--strict`: Enable TypeScript strict mode
- `--skip-git`: Let oh_my_skills manage Git initialization uniformly

---

## FastAPI

```bash
mkdir {PROJECT_NAME} && cd {PROJECT_NAME}
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install fastapi uvicorn[standard]
```

**Recommended directory structure**:
```
{PROJECT_NAME}/
├── app/
│   ├── __init__.py
│   ├── main.py           # FastAPI application entry point
│   ├── routers/           # Route modules
│   ├── models/            # Data models
│   ├── schemas/           # Pydantic Schema
│   └── services/          # Business logic
├── tests/
├── requirements.txt
└── pyproject.toml
```

---

## Flutter

```bash
flutter create {PROJECT_NAME} \
  --org com.{ORGANIZATION} \
  --platforms ios,android \
  --template app
```

**Additional steps**:
```bash
cd {PROJECT_NAME}
# Add common dependencies
flutter pub add dio riverpod go_router
flutter pub add -d build_runner riverpod_generator
```
