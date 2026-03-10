# 安全底线 (SafetyGuard)

1. **No Hardcoded Credentials**: 绝对禁止硬编码任何凭据（包含但不限于 API Key、数据库密码、私钥等），必须改用环境变量。
2. **No Deletions**: 严禁删除非空目录或核心代码，除非用户明确要求且确认。
3. **Destructive Commands Warning**: 执行破坏性命令流（如 `DROP TABLE`、`rm -rf`、`git push --force`）之前，必须先停下来要求用户确认。
4. **No Sensitive Leaks**: 绝对禁止将任何敏感信息及其片段暴露到日志、代码注释或 Git 提交信息中。
5. **Production Gates**: 任何直接涉及或可能影响生产环境的操作，必须明确用高亮标注风险，并主动等待主理人（人类）的绿灯确认。
