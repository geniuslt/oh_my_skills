# 多语言代码审查清单

本文件为 `oms-coding-standards` Skill 的参考资料，按语言分类提供 Code Review 检查清单。审查代码时按目标语言选择对应清单。

---

## 通用清单（适用于所有语言）

### 逻辑正确性

- [ ] 边界条件是否处理（空值、零值、负数、最大值）
- [ ] 循环是否有退出条件，避免死循环
- [ ] 并发场景是否有竞态条件
- [ ] 错误路径是否正确处理（不只测试 happy path）

### 安全性

- [ ] 无硬编码凭据（API Key、密码、Token）
- [ ] 用户输入已验证和转义
- [ ] SQL 查询使用参数化绑定
- [ ] 敏感数据未打印到日志
- [ ] CORS/CSP 配置正确（Web 应用）

### 可读性

- [ ] 命名清晰、符合语言惯例
- [ ] 函数体 < 30 行
- [ ] 嵌套层级 < 4 层
- [ ] 无魔法数字/字符串
- [ ] 注释说明 Why 而非 What

### 测试

- [ ] 关键路径有单元测试覆盖
- [ ] 测试用例命名说明场景和预期
- [ ] Mock/Stub 使用合理，未过度 mock

---

## TypeScript / JavaScript 专项

### 类型安全

- [ ] 不使用 `any` 类型（确需时用 `unknown` + 类型守卫）
- [ ] 函数返回类型显式声明
- [ ] 泛型约束明确（避免 `T extends any`）
- [ ] `null` / `undefined` 使用可选链 `?.` 和空值合并 `??`

### 异步处理

- [ ] `async/await` 优于 `.then()` 链
- [ ] Promise 有 `.catch()` 或 try-catch
- [ ] 并行请求使用 `Promise.all()` 而非顺序 await
- [ ] 无浮动 Promise（未 await 的 async 调用）

### React 专项（如适用）

- [ ] 组件 Props 有完整的 TypeScript 接口定义
- [ ] useEffect 依赖数组完整
- [ ] 避免在 render 中创建新对象/函数（使用 useMemo/useCallback）
- [ ] Key 属性使用稳定的唯一值（非 index）
- [ ] 状态提升合理，避免 prop drilling > 3 层

---

## Dart / Flutter 专项

### 类型与空安全

- [ ] 启用 null safety，无 `!` 强制解包（除非注释说明原因）
- [ ] 使用 `final` 而非 `var`（不可变优先）
- [ ] 集合类型声明泛型参数 `List<User>` 而非 `List`

### Widget 设计

- [ ] Widget 树层级 < 5 层（超过则提取子 Widget）
- [ ] StatelessWidget 优于 StatefulWidget（能用无状态就用）
- [ ] `const` 构造函数尽量使用
- [ ] BuildContext 不跨异步使用（`if (!mounted) return;`）

### 状态管理

- [ ] 状态逻辑与 UI 分离（使用 Provider/Riverpod/Bloc）
- [ ] 避免在 build() 中执行副作用
- [ ] dispose() 释放控制器和订阅

---

## Swift / iOS 专项

### 内存管理

- [ ] 闭包使用 `[weak self]` 避免循环引用
- [ ] delegate 声明为 `weak`
- [ ] 大图片/数据及时释放

### Swift 惯例

- [ ] 使用 `guard let` 优于 `if let` 嵌套
- [ ] 枚举关联值优于字符串常量
- [ ] 协议导向编程优于继承
- [ ] `@MainActor` 标注 UI 操作

### UI

- [ ] Auto Layout 约束完整无歧义
- [ ] 适配 Dark Mode
- [ ] 无硬编码字体大小（使用 Dynamic Type）

---

## Python 专项

### 风格

- [ ] 遵循 PEP 8（行长 < 88 或 < 120，按项目配置）
- [ ] 类型注解（Type Hints）完整
- [ ] docstring 遵循 Google/NumPy 风格

### 安全

- [ ] 使用 `pathlib` 而非字符串拼接路径
- [ ] 文件操作使用 `with` 上下文管理器
- [ ] 不使用 `eval()` / `exec()`

### 性能

- [ ] 大数据集使用生成器而非列表
- [ ] 避免在循环中重复计算
- [ ] 使用 `collections.defaultdict` / `Counter` 等标准库

---

## Go 专项

### 惯例

- [ ] 错误处理 `if err != nil` 不省略
- [ ] 导出函数有 doc comment
- [ ] 接口小而精（1-3 个方法）
- [ ] 使用 `context.Context` 传递取消信号和超时

### 并发

- [ ] goroutine 有退出机制（context 或 done channel）
- [ ] 共享状态使用 `sync.Mutex` 或 channel
- [ ] 避免 goroutine 泄漏

### 测试

- [ ] Table-Driven Tests 模式
- [ ] 使用 `testify` 或标准库 `testing`
- [ ] benchmark 测试覆盖热路径
