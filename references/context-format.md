# context-{hash}.md 文件格式规范

## 文件命名

```
.cc-context/context-{hash}.md
.cc-context/context-{hash}-dirty.md  # 工作区有未提交改动时
```

其中 `{hash}` 为 `git rev-parse --short=8 HEAD` 的输出（8位 commit hash）。

---

## 文件结构

```markdown
# Context Snapshot — {hash}

## 版本信息
- commit: {8位hash}
- 时间: {YYYY-MM-DD HH:MM}
- message: "{commit message}"
- 作者: {author}
- 前一版本: {prev_hash 或 "none"}

## 修改文件
{修改文件列表，每行一个，前加 -}

---

## 开发摘要

### 本次目标
{本次开发的主要目标，1-3句话}

### 已完成工作
{按功能点列举，具体到文件和函数级别}
- [ ] {功能点 1}（{相关文件}）
- [ ] {功能点 2}（{相关文件}）

### 遇到的问题
{遇到了什么困难，如何解决的}
- 问题：{描述}
  解决：{方案}

### 关键技术决策
{做了哪些重要决策，选择了什么方案，为什么}
- 决策：{内容}
  理由：{原因}

### 代码要点
{重要的实现细节，算法，数据结构等}

### 下一步计划
{接下来要做什么}
- [ ] {待办事项 1}
- [ ] {待办事项 2}

---

## 附加记录 {（若追加更新，每次追加一个此区块）}

### 更新时间：{YYYY-MM-DD HH:MM}
{追加的内容}
```

---

## 写作规范

1. **简洁准确**：每个条目用 1-3 句话，避免冗余
2. **具体可操作**：涉及文件时写明路径，涉及函数时写明函数名
3. **问题导向**：重点记录「遇到了什么、如何解决」
4. **决策记录**：明确写出「选了什么方案、没选什么、为什么」
5. **追加不覆盖**：同一版本多次保存时，在末尾追加「附加记录」区块

---

## 示例

```markdown
# Context Snapshot — a1b2c3d4

## 版本信息
- commit: a1b2c3d4
- 时间: 2026-04-09 10:30
- message: "实现用户登录功能"
- 作者: Troy Zhang
- 前一版本: b9c8d7e6

## 修改文件
- auth.py
- models/user.py
- routers/auth.py
- tests/test_auth.py

---

## 开发摘要

### 本次目标
实现基于 JWT 的用户登录和 token 刷新机制，支持密码加密存储。

### 已完成工作
- [x] 用户登录接口（routers/auth.py: POST /login）
- [x] JWT token 生成与验证（auth.py: create_token, verify_token）
- [x] 密码 bcrypt 加密（models/user.py: hash_password）
- [x] token 刷新接口（routers/auth.py: POST /refresh）

### 遇到的问题
- 问题：CORS 配置导致前端无法携带 Authorization header
  解决：在 FastAPI 中间件中添加 allow_headers=["Authorization"]

### 关键技术决策
- 决策：选择 JWT 而非 session
  理由：项目为无状态 API，JWT 更适合水平扩展
- 决策：bcrypt 强度设为 12
  理由：在安全性和性能间取得平衡（测试环境响应 ~200ms）

### 代码要点
token 刷新逻辑在 auth.py:87，使用了滑动窗口策略：
refresh token 有效期 30 天，每次刷新后重置计时。

### 下一步计划
- [ ] 实现用户注册接口
- [ ] 添加邮箱验证功能
- [ ] 编写登录接口的集成测试
```
