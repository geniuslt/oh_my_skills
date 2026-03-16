# 各框架非交互式脚手架命令速查

> 本文件为 `oms-init-agent-project` 的参考指南，汇总主流框架的非交互式初始化命令。
> Agent 在执行 Step 2 时查阅此文件，根据用户指定的技术栈选取对应命令。

---

## 前端框架

### Next.js (React)

```bash
npx create-next-app@latest {项目名} --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-{npm|pnpm|yarn}
```

**关键参数说明**:
- `--app`: 使用 App Router（Next.js 13+ 推荐）
- `--src-dir`: 代码放在 `src/` 目录下，与配置文件分离
- `--import-alias "@/*"`: 统一路径别名

### Vue 3 (Vite)

```bash
npm create vue@latest {项目名} -- --typescript --jsx --router --pinia --eslint --prettier
```

**关键参数说明**:
- `--typescript`: 启用 TypeScript 支持
- `--router`: 集成 Vue Router
- `--pinia`: 集成 Pinia 状态管理

### Nuxt 3

```bash
npx nuxi@latest init {项目名} --package-manager {npm|pnpm|yarn}
```

### Svelte (SvelteKit)

```bash
npx sv create {项目名} --template minimal --types ts
```

### Angular

```bash
npx @angular/cli@latest new {项目名} --style=scss --routing --ssr=false --skip-git
```

---

## 后端框架

### Node.js (Express + TypeScript)

```bash
mkdir {项目名} && cd {项目名}
npm init -y
npm install express
npm install -D typescript @types/express @types/node ts-node nodemon
npx tsc --init --rootDir src --outDir dist --strict --esModuleInterop
```

### Nest.js

```bash
npx @nestjs/cli@latest new {项目名} --package-manager {npm|pnpm|yarn} --strict
```

### Go (Gin)

```bash
mkdir {项目名} && cd {项目名}
go mod init {module-path}
go get -u github.com/gin-gonic/gin
```

### Python (FastAPI)

```bash
mkdir {项目名} && cd {项目名}
python -m venv .venv
pip install fastapi uvicorn[standard]
```

### Spring Boot (Java/Kotlin)

```bash
# 使用 Spring Initializr CLI
curl https://start.spring.io/starter.zip \
  -d type=gradle-project \
  -d language=kotlin \
  -d dependencies=web,data-jpa,security \
  -d name={项目名} \
  -o {项目名}.zip && unzip {项目名}.zip -d {项目名}
```

---

## 移动端框架

### Flutter

```bash
flutter create {项目名} --org com.example --platforms ios,android --template app
```

### React Native (Expo)

```bash
npx create-expo-app@latest {项目名} --template blank-typescript
```

---

## 全栈框架

### T3 Stack (Next.js + tRPC + Prisma + Tailwind)

```bash
npx create-t3-app@latest {项目名} --CI
```

### Supabase + Next.js

```bash
npx create-next-app@latest {项目名} --typescript --tailwind --eslint --app --src-dir --import-alias "@/*"
cd {项目名}
npm install @supabase/supabase-js @supabase/ssr
npx supabase init
```

---

## 通用注意事项

1. **所有命令必须是非交互式的**，即不会弹出问卷阻塞 Agent
2. 如果某个框架的 CLI 没有提供完整的非交互式参数，使用 `--yes` 或 `--default` 跳过
3. 命令执行后必须检查退出码，失败时向用户报告错误而非静默继续
4. 优先使用用户指定的包管理器（npm/pnpm/yarn），未指定时须询问
