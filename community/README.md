# Community Skills

项目特定的模板类 Skills，不会通过 `install.ps1` 自动分发到全局。

## 使用方式

当某个项目需要用到这里的 Skill 时，手动复制到项目的 `.agents/skills/` 或 `.claude/skills/` 目录。

```bash
# 示例：在我的 Vue 项目中使用 vue-element-plus skill
cp -r community/vue-element-plus/ my-project/.agents/skills/vue-element-plus/
```
