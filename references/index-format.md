# index-{hash}.md 文件格式规范

## 文件命名

```
.cc-context/index-{hash}.md
```

与对应的 `context-{hash}.md` 配对存在。

---

## 文件结构

```markdown
# 索引 {hash}

## 版本信息
- commit: {8位hash}
- 时间: {YYYY-MM-DD HH:MM}
- message: "{commit message}"
- 前一版本: {prev_hash 或 "none"}

## 关键词

技术栈: [{技术1}, {技术2}, ...]
功能模块: [{模块1}, {模块2}, ...]
文件: [{文件路径1}, {文件路径2}, ...]
问题与方案: [{问题描述}, ...]
决策记录: [{决策描述}, ...]
外部依赖: [{依赖名称}, ...]

## 搜索摘要
{50字以内的一句话摘要，用于 MASTER-INDEX 展示}

## 关联版本
前一版本: {prev_hash}
后续版本: {next_hash 或 "TBD"}
```

---

## 关键词提炼规则

### 技术栈
提炼代码中实际使用的技术、框架、库名称。
- 编程语言：Python, TypeScript, Go...
- 框架：FastAPI, Next.js, Django...
- 数据库：PostgreSQL, Redis, SQLite...
- 工具：Docker, pytest, ESLint...

### 功能模块
提炼实现的业务功能，使用动词+名词形式。
- 用户认证, token刷新, 密码加密
- 文件上传, 图片压缩, 批量导出

### 文件
只列出核心实现文件（非测试、非配置），相对于项目根目录。

### 问题与方案
将遇到的问题提炼为「问题关键词」。
- CORS配置, token过期处理, 内存泄漏排查

### 决策记录
将技术决策提炼为可搜索的词组。
- JWT vs Session, bcrypt强度12, 单例模式

### 外部依赖
新引入的 npm/pip/brew 包。

---

## 示例

```markdown
# 索引 a1b2c3d4

## 版本信息
- commit: a1b2c3d4
- 时间: 2026-04-09 10:30
- message: "实现用户登录功能"
- 前一版本: b9c8d7e6

## 关键词

技术栈: [FastAPI, JWT, PostgreSQL, bcrypt, python-jose]
功能模块: [用户认证, token刷新, 密码加密, CORS配置]
文件: [auth.py, models/user.py, routers/auth.py, tests/test_auth.py]
问题与方案: [CORS跨域header, token滑动窗口刷新]
决策记录: [JWT而非session, bcrypt强度12, 无状态API设计]
外部依赖: [python-jose, passlib, bcrypt]

## 搜索摘要
实现JWT用户登录和token刷新，解决CORS问题，bcrypt密码加密

## 关联版本
前一版本: b9c8d7e6
后续版本: TBD
```
