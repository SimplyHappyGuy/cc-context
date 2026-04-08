# cc-context — Persistent Context for Claude Code

> **Give Claude Code a memory that survives across sessions.**
> Snapshot your conversation context by git version, build a keyword index library, and permanently solve the "context wipe" problem in long-running projects.

---

## What problem does this solve?

Sound familiar?

- **Context compressed without warning**: Hundreds of turns of conversation get force-compacted, and Claude suddenly "forgets" the architectural decision you finalized two days ago
- **Starting a new session**: After `/clear`, you spend 10 minutes re-explaining project background, tech choices, and current progress — all over again
- **Context window maxed out**: Mid-way through a complex feature, the context fills up and your entire conversation history vanishes
- **Critical decisions lost**: "Why did we choose JWT over sessions again?" — Claude doesn't know. Neither do you anymore.

**cc-context was built to fix exactly this.**

It creates a lightweight context persistence system inside your project: every `git commit` automatically saves structured raw material; every `/cc-save` has Claude distill the current conversation into a versioned snapshot with a keyword index. No matter how many times your context gets wiped, the essential information is never lost.

---

## Core capabilities

| Capability | Description |
|------------|-------------|
| **Auto-archive** | git hook silently saves raw material after every commit — zero interruption |
| **Smart summary** | Claude distills conversation into structured snapshots (goal / done / problems / decisions / next steps) |
| **Keyword index** | Multi-dimensional indexing by tech stack, feature module, file path, and decision records |
| **Auto-restore** | When a new session starts, Claude proactively reads the index and restores your context summary |
| **History search** | `/cc-search JWT auth` — find a technical decision from two months ago in seconds |
| **Cross-project search** | Register multiple projects and search across all of them by keyword |
| **Version timeline** | `/cc-link user-auth` — trace the full evolution of any topic across versions |

---

## Installation

```bash
# 1. Clone the Skill into ~/.claude/skills/
git clone https://github.com/SimplyHappyGuy/cc-context ~/.claude/skills/cc-context

# 2. Inside your project, run this in a Claude Code conversation:
/cc-install
```

That's it. Everything after that is automatic.

---

## Workflow

### Daily development

```
Start working
  └─ Claude auto-detects .cc-context/, restores history summary

Code, chat normally

git commit -m "implement user login"
  └─ hook auto-saves raw-{hash}.json

/cc-save
  └─ Claude generates summary + index, writes to .cc-context/

Done for the day
```

### Restoring context

```
New session or first message after /clear
  └─ Claude proactively tells you:
     "📂 Context restored from history:
      - Version a1b2c3d4 (2026-04-09): Implemented JWT login, fixed CORS
      - Next step: user registration endpoint"
```

### Searching history

```
/cc-search JWT auth
/cc-show a1b2c3d4
search history for database design
/cc-link user-auth      ← view topic evolution timeline across versions
```

---

## Commands

| Command | Purpose |
|---------|---------|
| `/cc-install` | Install git hook and directory structure for current project |
| `/cc-save` | Manually save current conversation summary as a version snapshot |
| `/cc-search [keyword]` | Search the keyword index |
| `/cc-show [hash]` | Display the full context for a specific version |
| `/cc-link [keyword]` | Aggregate a topic across versions, show evolution timeline |
| `/cc-register` | Register project to global index for cross-project search |
| `/cc-status` | Show installation and usage status for current project |
| `search history for [...]` | Natural language search — no need to remember command syntax |

---

## File structure

After installation, your project gets a `.cc-context/` directory (recommended to add to `.gitignore`):

```
.cc-context/
├── context-a1b2c3d4.md    # Conversation snapshot for this commit
├── index-a1b2c3d4.md      # Keyword index for this version
├── MASTER-INDEX.md         # Cross-version aggregated index (keyword → version → file)
└── .cc-context-config.json
```

---

## Design principles

- **No external API calls**: The git hook only saves structured raw material — no API calls, zero impact on your commit flow
- **Claude handles the intelligence**: Summarization, keyword extraction, and context restoration all happen within the Claude session
- **Local-first**: All data stays on your machine, nothing is uploaded anywhere
- **Progressive**: You don't need to `/cc-save` every time — use it when you need it, and it works immediately

---

## Contributing & Feedback

This Skill was designed for power users of Claude Code, and was itself built using Claude Code — `cc-context` used itself during its own development.

If you run into issues, have ideas for improvement, or want to share how you're using it:

- Open an [Issue](../../issues) to describe a problem or suggestion
- Submit a [PR](../../pulls) to contribute improvements
- Share useful tips in the Issues section

**This project is actively maintained.** Planned features include:
- [ ] Auto-link `git commit messages` to context snapshots
- [ ] MASTER-INDEX visualization (Markdown timeline diagram)
- [ ] Team collaboration mode (share `.cc-context/` in team repos)
- [ ] Integration with Claude Code's built-in `/memory` feature

---

## License

MIT

---

# cc-context — Claude Code 上下文持久化 Skill

> **让 Claude Code 拥有跨会话记忆。**
> 按 git 版本分段存档对话上下文，建立关键词索引库，彻底解决长期项目开发中的「上下文断档」问题。

---

## 这解决了什么问题？

你有没有遇到过这些场景：

- **对话压缩警告出现**：几百轮的对话被强制压缩，Claude 突然「忘记」了你们两天前确定的架构决策
- **新开一个 Session**：输入 `/clear` 后，需要花 10 分钟重新向 Claude 解释项目背景、技术选型、当前进度
- **Token 爆表**：一个复杂项目做到一半，上下文窗口撑不住了，只能眼睁睁看着历史对话消失
- **关键决策失忆**：「我们当时为什么选 JWT 而不是 Session？」— Claude 不知道了，你也忘了

**cc-context 就是为了解决这些问题而生的。**

它在你的项目中建立一套轻量的上下文持久化系统：每次 `git commit`，自动保存一份结构化的原始素材；每次执行 `/cc-save`，Claude 将当前对话的精华提炼为版本快照，并建立关键词索引。无论上下文被清空多少次，关键信息永远不会丢失。

---

## 核心能力

| 能力 | 说明 |
|------|------|
| **自动存档** | git hook 在每次 commit 后静默保存原始素材，零打扰 |
| **智能摘要** | Claude 将对话关键内容提炼为结构化快照（目标/完成/问题/决策/计划） |
| **关键词索引** | 按技术栈、功能模块、文件路径、决策记录多维度建立索引 |
| **自动恢复** | 新会话开始时，Claude 主动读取索引并恢复上下文摘要 |
| **历史检索** | `/cc-search JWT认证` — 3秒找到两个月前的技术决策 |
| **跨项目搜索** | 注册多个项目后，跨项目关键词联动检索 |
| **版本脉络** | `/cc-link 用户认证` — 追踪某个技术话题的完整演进历史 |

---

## 安装

```bash
# 1. 将 Skill 克隆到 ~/.claude/skills/
git clone https://github.com/SimplyHappyGuy/cc-context ~/.claude/skills/cc-context

# 2. 在你的项目中执行（在 Claude Code 对话中输入）
/cc-install
```

就这两步。之后的一切都是自动的。

---

## 使用流程

### 日常开发

```
开始工作
  └─ Claude 自动检测 .cc-context/，恢复历史摘要

开发功能，正常对话

git commit -m "实现用户登录"
  └─ hook 自动保存 raw-{hash}.json

/cc-save
  └─ Claude 生成摘要 + 索引，写入 .cc-context/

结束工作
```

### 恢复上下文

```
新 Session 或 /clear 后首次提问
  └─ Claude 主动提示：
     "📂 已从历史上下文恢复：
      - 版本 a1b2c3d4（2026-04-09）：实现JWT登录，解决CORS问题
      - 下一步：用户注册接口"
```

### 检索历史

```
/cc-search JWT认证
/cc-show a1b2c3d4
从历史查找 数据库设计
/cc-link 用户认证        ← 查看该话题的版本演进时间线
```

---

## 指令速查

| 指令 | 用途 |
|------|------|
| `/cc-install` | 为当前项目安装 git hook 和目录结构 |
| `/cc-save` | 手动保存当前对话摘要到版本快照 |
| `/cc-search [关键词]` | 搜索历史索引 |
| `/cc-show [hash]` | 显示特定版本的完整上下文 |
| `/cc-link [关键词]` | 关联多版本，查看话题演进脉络 |
| `/cc-register` | 注册到全局索引，启用跨项目搜索 |
| `/cc-status` | 查看当前项目安装和使用状态 |
| `从历史查找 [...]` | 自然语言搜索（无需记忆指令） |

---

## 文件结构

安装后，你的项目会多出一个 `.cc-context/` 目录（建议加入 `.gitignore`）：

```
.cc-context/
├── context-a1b2c3d4.md   # 该 commit 对应的对话上下文快照
├── index-a1b2c3d4.md     # 该版本的关键词索引
├── MASTER-INDEX.md        # 跨版本汇总索引（关键词→版本→文件）
└── .cc-context-config.json
```

---

## 设计原则

- **不依赖外部 API**：git hook 只保存结构化原始素材，不调用任何 API，对 commit 流程零影响
- **Claude 做智能部分**：摘要提炼、关键词归纳、上下文恢复由 Claude 在会话中完成
- **本地优先**：所有数据存在本地，不上传任何内容
- **渐进增强**：不用每次都 `/cc-save`，随时用随时有效果

---

## 欢迎使用与共建

这个 Skill 是为 Claude Code 深度用户设计的，它本身也是用 Claude Code 开发出来的——`cc-context` 在自己的开发过程中就在使用自己。

如果你在使用中遇到问题、有改进想法，或者想分享你的使用场景，欢迎：

- 提交 [Issue](../../issues) 描述问题或建议
- 提交 [PR](../../pulls) 贡献改进
- 在 Issue 区分享你觉得有价值的使用技巧

**这个项目会持续更新**，计划中的功能包括：
- [ ] 支持 `git commit message` 自动关联上下文摘要
- [ ] MASTER-INDEX 可视化（生成 Markdown 时间线图）
- [ ] 多人协作模式（共享 `.cc-context/` 到团队仓库）
- [ ] 与 Claude Code 的 `/memory` 功能联动

---

## License

MIT
