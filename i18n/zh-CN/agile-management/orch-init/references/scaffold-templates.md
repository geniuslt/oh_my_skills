# 多框架脚手架命令模板

> 本文件收录各主流框架的**非交互式**脚手架命令，确保 Agent 执行时不会阻塞等待用户输入。
> 所有命令均带上推荐的默认参数，开箱即用。

---

## 目录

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

**关键参数说明**:
- `--app`: 使用 App Router（Next.js 14+ 推荐）
- `--src-dir`: 代码放在 `src/` 下，与配置文件分离
- `--import-alias "@/*"`: 路径别名，简化深层 import

---

## Nuxt (Vue)

```bash
npx nuxi@latest init {PROJECT_NAME} --packageManager {PACKAGE_MANAGER} --gitInit
```

**补充步骤**:
```bash
cd {PROJECT_NAME}
# 安装 Element Plus（如需中后台 UI）
{PACKAGE_MANAGER} add element-plus @element-plus/icons-vue
# 安装 Tailwind
npx nuxi module add @nuxtjs/tailwindcss
```

---

## Angular

```bash
npx @angular/cli@latest new {PROJECT_NAME} \
  --routing --style=scss --ssr=false --skip-git=false \
  --package-manager={PACKAGE_MANAGER} --defaults
```

**关键参数说明**:
- `--defaults`: 跳过所有交互式询问，使用默认值
- `--routing`: 自动生成路由模块
- `--ssr=false`: 默认不开启 SSR（按需开启）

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

**补充步骤**（通用）:
```bash
cd {PROJECT_NAME}
{PACKAGE_MANAGER} install
# 安装 Tailwind（可选）
{PACKAGE_MANAGER} add -D tailwindcss @tailwindcss/vite
```

---

## Nest.js

```bash
npx @nestjs/cli@latest new {PROJECT_NAME} \
  --package-manager {PACKAGE_MANAGER} --strict --skip-git
```

**关键参数说明**:
- `--strict`: 启用 TypeScript 严格模式
- `--skip-git`: 由 oh_my_skills 统一管理 Git 初始化

---

## FastAPI

```bash
mkdir {PROJECT_NAME} && cd {PROJECT_NAME}
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install fastapi uvicorn[standard]
```

**推荐目录结构**:
```
{PROJECT_NAME}/
├── app/
│   ├── __init__.py
│   ├── main.py           # FastAPI 应用入口
│   ├── routers/           # 路由模块
│   ├── models/            # 数据模型
│   ├── schemas/           # Pydantic Schema
│   └── services/          # 业务逻辑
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

**补充步骤**:
```bash
cd {PROJECT_NAME}
# 添加常用依赖
flutter pub add dio riverpod go_router
flutter pub add -d build_runner riverpod_generator
```
