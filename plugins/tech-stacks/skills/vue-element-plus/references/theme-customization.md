# Element Plus Theme Customization Guide

> This file explains how to customize the Element Plus theme through CSS variables and SCSS overrides, suitable for branding needs in admin panel projects.

---

## Method 1: CSS Variable Overrides (Recommended)

Element Plus fully supports CSS variables since v2.2.0. This is the lightest customization method, requiring no SCSS.

### Global Override

In the project's entry style file (e.g., `src/styles/element-variables.css`):

```css
:root {
  /* Primary Color */
  --el-color-primary: #409eff;
  --el-color-primary-light-3: #79bbff;
  --el-color-primary-light-5: #a0cfff;
  --el-color-primary-light-7: #c6e2ff;
  --el-color-primary-light-8: #d9ecff;
  --el-color-primary-light-9: #ecf5ff;
  --el-color-primary-dark-2: #337ecc;

  /* Border Radius */
  --el-border-radius-base: 4px;
  --el-border-radius-small: 2px;
  --el-border-radius-round: 20px;

  /* Font */
  --el-font-size-base: 14px;
  --el-font-size-small: 12px;
  --el-font-size-large: 16px;
}
```

### Dark Mode Support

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

Import in `main.ts`:

```typescript
import 'element-plus/theme-chalk/dark/css-vars.css'
import '@/styles/element-variables.css'
```

---

## Method 2: SCSS Variable Overrides (Deep Customization)

Use SCSS overrides when you need to modify internal component styles.

### Vite Configuration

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

### Variable Override File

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

## Method 3: On-Demand Theme Color Generation Utility

When the brand color needs to be dynamically fetched from the server, generate the color scale at runtime:

```typescript
// src/utils/theme.ts
import { colord, extend } from 'colord'
import mixPlugin from 'colord/plugins/mix'

extend([mixPlugin])

/**
 * Generate the complete color scale required by Element Plus from a primary color
 * and inject CSS variables
 */
export function setThemeColor(primaryColor: string) {
  const el = document.documentElement
  const color = colord(primaryColor)
  const white = colord('#ffffff')
  const black = colord('#000000')

  el.style.setProperty('--el-color-primary', primaryColor)

  // Generate light-1 through light-9
  for (let i = 1; i <= 9; i++) {
    const mixed = color.mix(white, i * 0.1).toHex()
    el.style.setProperty(`--el-color-primary-light-${i}`, mixed)
  }

  // Generate dark-2
  const dark2 = color.mix(black, 0.2).toHex()
  el.style.setProperty('--el-color-primary-dark-2', dark2)
}
```

---

## Best Practices

1. **Prefer CSS variable overrides**: No build overhead, hot-reload friendly
2. **Use `html.dark` class name for unified dark mode switching**: Pair with VueUse's `useDark()` composable
3. **Do not directly modify source files in node_modules**: Changes will be lost during upgrades
4. **Centralize theme variable management**: Keep everything in the `src/styles/` directory, not scattered across components
