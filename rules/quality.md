# 质量标准 (Quality)

1. **Type Safety**: 代码必须类型安全。优先使用语言的原生强类型系统（如 TypeScript, Dart 等），绝不使用 `any` 或动态绕过。
2. **Pre-commit Checks**: 交付前必须确保 Lint 静态分析和 Build 编译均通过。
3. **No Placeholders**: 严禁留下 `TODO` 或 `FIXME` 占位符后提交，除非代码注释中清晰标注了负责人和修复计划时间。
4. **Test Driven**: 新增功能必须附带基本的单元测试或验证用例。
5. **Naming Conventions**: 变量和函数命名必须清晰可读，禁止使用无意义或单字母缩写。
6. **Architecture Alignment**: 文件布局和代码组织必须严格遵循项目现有的架构约定和目录结构。
