# cc-context 指令详细说明

## 指令速查表

| 指令 | 用途 | 触发方式 |
|------|------|---------|
| `/cc-install` | 为当前项目安装 git hook | 手动，项目初始化时执行一次 |
| `/cc-save` | 保存当前对话上下文到版本文件 | 手动，推荐每次 commit 后执行 |
| `/cc-search [关键词]` | 搜索历史索引 | 手动 |
| `/cc-show [hash]` | 显示特定版本上下文 | 手动 |
| `/cc-link [关键词]` | 关联多版本相关内容 | 手动 |
| `/cc-register` | 注册项目到全局索引 | 手动，需要跨项目搜索时执行 |
| `/cc-status` | 查看当前项目 cc-context 状态 | 手动 |
| `从历史查找 [关键词]` | 自然语言搜索历史 | 对话中直接说 |

---

## 详细说明

### `/cc-install`

**用途**：一键为当前 git 项目安装 cc-context 系统。

**前提条件**：
- 当前目录是 git 仓库（存在 `.git/`）
- 已安装 `~/.claude/skills/cc-context/` Skill

**执行效果**：
1. 创建 `.cc-context/` 目录
2. 安装 `.git/hooks/post-commit` hook
3. 创建 `.cc-context/.cc-context-config.json` 配置文件
4. 创建 `.cc-context/MASTER-INDEX.md` 空索引
5. 将 `.cc-context/` 添加到 `.gitignore`（可选）

**底层调用**：`bash ~/.claude/skills/cc-context/scripts/install-hook.sh`

---

### `/cc-save`

**用途**：手动将当前对话内容摘要保存为版本快照。

**使用时机**：
- 完成一个功能模块后
- 遇到复杂问题并解决后
- 准备结束当前会话前
- 对话 token 接近上限时

**执行步骤**（Claude 会自动完成）：
1. 运行 `save-context.sh` 获取版本信息
2. 将当前对话关键内容整理为摘要
3. 写入 `.cc-context/context-{hash}.md`
4. 提炼关键词，写入 `.cc-context/index-{hash}.md`
5. 更新 `.cc-context/MASTER-INDEX.md`

**注意**：同一个 commit hash 对应的文件若已存在，新内容会追加而非覆盖。

---

### `/cc-search [关键词]`

**用途**：在 MASTER-INDEX.md 中搜索包含指定关键词的版本。

**用法示例**：
```
/cc-search JWT认证
/cc-search 用户登录 密码加密
/cc-search FastAPI PostgreSQL
```

**搜索逻辑**：
- 在 MASTER-INDEX.md 的关键词列中进行模糊匹配
- 支持多关键词（AND 逻辑）
- 返回匹配版本列表，按相关度排序

**输出格式**：
```
找到 2 个相关版本：
1. a1b2c3d4（2026-04-09 10:30）
   摘要：实现JWT用户登录和token刷新
   匹配关键词：[JWT, 用户认证, bcrypt]

2. e5f6g7h8（2026-04-08 15:20）
   摘要：搭建FastAPI项目基础架构
   匹配关键词：[FastAPI, PostgreSQL]

是否加载某个版本的完整上下文？输入版本号或序号。
```

---

### `/cc-show [hash]`

**用途**：显示特定版本的完整上下文快照和关键词索引。

**用法示例**：
```
/cc-show a1b2c3d4
/cc-show a1b2c3d4-dirty
```

**输出内容**：
1. 版本基本信息（commit、时间、message）
2. 关键词索引（来自 `index-{hash}.md`）
3. 上下文摘要（来自 `context-{hash}.md`）
4. 可选：`git show --stat {hash}` 的代码变更统计

---

### `/cc-link [关键词]`

**用途**：汇总所有版本中与某个关键词相关的内容，展示演进脉络。

**用法示例**：
```
/cc-link 用户认证
/cc-link 数据库设计
```

**输出格式**：
```
"用户认证" 相关历史（共 3 个版本）：

[b9c8d7e6 | 2026-04-08] 初步设计认证方案
  - 决定使用 JWT
  - 设计 User 数据模型

[a1b2c3d4 | 2026-04-09] 实现登录接口
  - 完成 /login 和 /refresh 接口
  - 解决 CORS 问题

[c3d4e5f6 | 2026-04-10] 添加邮箱验证
  - 集成 SendGrid
  - 实现邮箱验证流程
```

---

### `/cc-register`

**用途**：将当前项目注册到 `~/.cc-global-index/`，启用跨项目搜索。

**执行效果**：
1. 在 `~/.cc-global-index/projects.json` 中添加项目记录
2. 将当前项目的 MASTER-INDEX.md 摘要同步到全局索引

**查看全局索引**：注册后可通过 `从历史查找 [关键词]` 在所有已注册项目中搜索。

---

### `/cc-status`

**用途**：快速查看当前项目的 cc-context 安装和使用状态。

**输出示例**：
```
cc-context 状态 — my-project

安装状态：已安装
  - .cc-context/ 目录：存在
  - git hook：已安装（.git/hooks/post-commit）
  - 配置文件：存在

版本统计：
  - 总版本数：5
  - 待处理原始素材：1（raw-c3d4e5f6.json）

最近版本：
  - c3d4e5f6（2026-04-10 14:20）：添加邮箱验证
  - a1b2c3d4（2026-04-09 10:30）：实现用户登录功能
  - b9c8d7e6（2026-04-08 09:15）：搭建项目基础架构

索引统计：
  - 关键词总数：23
  - 已索引版本：4
```

---

### 自然语言：`从历史查找 [关键词]`

**触发词**：
- 「从历史查找 XXX」
- 「搜索历史中的 XXX」
- 「历史里有没有 XXX 相关的内容」
- 「之前是怎么处理 XXX 的」

**等同于** `/cc-search`，但以对话方式呈现结果，无需用户记忆指令格式。

---

## 工作流推荐

### 日常开发流程
```
1. 开始工作 → Claude 自动检测 .cc-context/ 并恢复上下文
2. 开发功能 → 正常对话
3. git commit → hook 自动保存原始素材
4. 执行 /cc-save → Claude 生成摘要+索引
5. 结束工作
```

### 上下文恢复流程
```
1. 新会话开始 → Claude 自动读取 MASTER-INDEX.md
2. 若需要详细上下文 → /cc-search 或 /cc-show
3. 恢复开发
```

### 跨项目参考流程
```
1. 在各项目中执行 /cc-register
2. 在任意项目中 → 从历史查找 [关键词]
3. Claude 在全局索引中搜索，找到相关项目和版本
4. 根据需要加载具体上下文
```
