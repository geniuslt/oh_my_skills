# 项目目录结构参考

> 本文件展示 oh_my_skills Agent 脚手架在不同项目类型下的**推荐目录布局**。
> Agent 目录（`.agents/` + `docs/master/`）为固定结构，业务代码目录随技术栈调整。

---

## 通用 Agent 协作层（所有项目必备）

```
.agents/
  profiles/                     # 角色 Profile（扁平化）
    orchestrator.md             # 初始化时唯一自动生成的角色
  memory/
    inbox/                      # 任务简报分发区
    logs/                       # 交付日志
    archive/                    # Sprint 归档区

docs/
  master/
    TASK_BOARD.md               # 任务看板 (SSOT)
```

---

## 前端项目（Next.js / Nuxt / Vite）

```
{PROJECT_NAME}/
├── .agents/                    # Agent 协作层（见上）
├── docs/
│   ├── master/
│   │   └── TASK_BOARD.md
│   ├── 0_discovery/            # 调研文档（按需创建）
│   └── 1_prd/                  # 产品文档（按需创建）
├── src/
│   ├── components/             # 通用组件
│   ├── pages/ 或 app/          # 页面 / 路由
│   ├── stores/ 或 composables/ # 状态管理
│   ├── services/               # API 调用层
│   ├── types/                  # TypeScript 类型定义
│   └── utils/                  # 工具函数
├── public/                     # 静态资源
├── tests/                      # 测试代码
├── .gitignore
├── package.json
├── tsconfig.json
└── README.md
```

---

## 后端项目（Nest.js / FastAPI / Go）

```
{PROJECT_NAME}/
├── .agents/                    # Agent 协作层
├── docs/
│   ├── master/
│   │   └── TASK_BOARD.md
│   └── specs/                  # API 接口规范
├── src/
│   ├── modules/                # 业务模块（按领域划分）
│   ├── common/                 # 公共中间件 / 拦截器 / 管道
│   ├── config/                 # 配置管理
│   └── database/               # 数据库 Migration / Seed
├── tests/
├── .env.example                # 环境变量模板（不提交 .env）
├── .gitignore
└── README.md
```

---

## 全栈项目（Monorepo）

```
{PROJECT_NAME}/
├── .agents/                    # Agent 协作层
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── apps/
│   ├── web/                    # 前端应用
│   └── api/                    # 后端服务
├── packages/
│   ├── shared/                 # 共享类型 / 工具
│   └── ui/                     # 共享 UI 组件库
├── .gitignore
├── package.json                # Workspace 根配置
├── turbo.json 或 pnpm-workspace.yaml
└── README.md
```

---

## 移动端项目（Flutter / iOS）

```
{PROJECT_NAME}/
├── .agents/                    # Agent 协作层
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── lib/                        # Flutter: Dart 业务代码
│   ├── features/               # 按功能模块划分
│   ├── core/                   # 核心层（网络、存储、路由）
│   └── shared/                 # 共享 Widget / 工具
├── test/                       # 测试代码
├── assets/                     # 资源文件
├── pubspec.yaml                # Flutter 依赖
├── .gitignore
└── README.md
```

---

## Supabase 全栈项目

```
{PROJECT_NAME}/
├── .agents/                    # Agent 协作层
├── docs/
│   └── master/
│       └── TASK_BOARD.md
├── src/                        # 前端代码
├── supabase/
│   ├── functions/              # Edge Functions
│   │   └── _shared/            # 公共模块（CORS、鉴权）
│   ├── migrations/             # 数据库 Migration
│   └── seed.sql                # 种子数据
├── .gitignore
└── README.md
```
