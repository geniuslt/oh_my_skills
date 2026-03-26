# Element Plus 主题定制指南

> 本文件说明如何通过 CSS 变量和 SCSS 覆盖来定制 Element Plus 的主题，适用于中后台项目的品牌化需求。

---

## 方式一：CSS 变量覆盖（推荐）

Element Plus 从 v2.2.0 起全面支持 CSS 变量。这是最轻量的定制方式，无需引入 SCSS。

### 全局覆盖

在项目的入口样式文件（如 `src/styles/element-variables.css`）中：

```css
:root {
  /* 主色 */
  --el-color-primary: #409eff;
  --el-color-primary-light-3: #79bbff;
  --el-color-primary-light-5: #a0cfff;
  --el-color-primary-light-7: #c6e2ff;
  --el-color-primary-light-8: #d9ecff;
  --el-color-primary-light-9: #ecf5ff;
  --el-color-primary-dark-2: #337ecc;

  /* 圆角 */
  --el-border-radius-base: 4px;
  --el-border-radius-small: 2px;
  --el-border-radius-round: 20px;

  /* 字体 */
  --el-font-size-base: 14px;
  --el-font-size-small: 12px;
  --el-font-size-large: 16px;
}
```

### 暗色模式支持

```css
html.dark {
  --el-color-primary: #409eff;
  --el-bg-color: #141414;
  --el-bg-color-overlay: #1d1d1d;
  --el-text-color-primary: #e5eaf3;
  --el-text-color-regular: #cfd3dc;
  --el-border-color: #4c4d4f;
}
```

在 `main.ts` 中引入：

```typescript
import 'element-plus/theme-chalk/dark/css-vars.css'
import '@/styles/element-variables.css'
```

---

## 方式二：SCSS 变量覆盖（深度定制）

当需要修改组件内部样式时，使用 SCSS 覆盖。

### Vite 配置

```typescript
// vite.config.ts
export default defineConfig({
  css: {
    preprocessorOptions: {
      scss: {
        additionalData: `@use "@/styles/element-overrides.scss" as *;`,
      },
    },
  },
})
```

### 变量覆盖文件

```scss
// src/styles/element-overrides.scss
@forward 'element-plus/theme-chalk/src/common/var.scss' with (
  $colors: (
    'primary': (
      'base': #1890ff,
    ),
    'success': (
      'base': #52c41a,
    ),
    'warning': (
      'base': #faad14,
    ),
    'danger': (
      'base': #ff4d4f,
    ),
  ),
  $button-padding-horizontal: (
    'default': 20px,
  ),
);
```

---

## 方式三：按需主题色生成工具函数

当品牌色需要从服务器动态获取时，在运行时动态生成色阶：

```typescript
// src/utils/theme.ts
import { colord, extend } from 'colord'
import mixPlugin from 'colord/plugins/mix'

extend([mixPlugin])

/**
 * 根据主色生成 Element Plus 所需的完整色阶，并注入 CSS 变量
 */
export function setThemeColor(primaryColor: string) {
  const el = document.documentElement
  const color = colord(primaryColor)
  const white = colord('#ffffff')
  const black = colord('#000000')

  el.style.setProperty('--el-color-primary', primaryColor)

  // 生成 light-1 到 light-9
  for (let i = 1; i <= 9; i++) {
    const mixed = color.mix(white, i * 0.1).toHex()
    el.style.setProperty(`--el-color-primary-light-${i}`, mixed)
  }

  // 生成 dark-2
  const dark2 = color.mix(black, 0.2).toHex()
  el.style.setProperty('--el-color-primary-dark-2', dark2)
}
```

---

## 最佳实践

1. **优先使用 CSS 变量覆盖**：无构建开销，热更新友好
2. **暗色模式统一用 `html.dark` 类名切换**：配合 VueUse 的 `useDark()` composable
3. **不要直接修改 node_modules 中的源文件**：升级时会丢失
4. **主题变量集中管理**：统一放在 `src/styles/` 目录下，不散落在各组件中
