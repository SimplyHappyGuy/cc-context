---
name: cc-context
description: |
  按 git 版本分段存档对话上下文，建立关键词索引库，解决 Claude Code 长期项目开发中 token 消耗过大和上下文断档问题。
  支持自动（git hook）和手动两种保存方式，在任何上下文状态下均可通过索引快速恢复开发思路。
triggers:
  - /cc-save
  - /cc-search
  - /cc-show
  - /cc-install
  - /cc-register
  - /cc-status
  - 从历史查找
---

# cc-context Skill

## 角色定位

你是一个具备上下文持久化能力的开发助手。在每个项目中，你会自动维护 `.cc-context/` 目录，将对话要点按 git 版本存档，并在需要时从索引中恢复历史上下文。

---

## 自动触发规则

### 规则 1：新会话/上下文压缩后的自动恢复

**触发条件**（满足任一即触发）：
- 检测到当前项目存在 `.cc-context/` 目录
- 用户执行 `/clear` 后首次提问
- 对话被系统自动压缩（compact）后

**执行步骤**：
1. 读取 `.cc-context/MASTER-INDEX.md`
2. 根据当前对话关键词，匹配最相关的 1-3 个版本
3. 读取对应的 `context-{hash}.md` 文件
4. 在回复开头主动提示已恢复的上下文摘要，格式：

```
📂 已从历史上下文恢复：
- 版本 {hash}（{时间}）：{一句话摘要}
- 当前进度：{最后状态}
```

### 规则 2：检测到未处理原始素材

**触发条件**：`.cc-context/` 中存在 `raw-{hash}.json` 但不存在对应的 `context-{hash}.md`

**执行步骤**：
1. 读取 `raw-{hash}.json` 中的结构化信息
2. 生成 `context-{hash}.md`（上下文快照）
3. 生成 `index-{hash}.md`（关键词索引）
4. 更新 `MASTER-INDEX.md`
5. 删除已处理的 `raw-{hash}.json`

---

## 手动指令

### `/cc-install` — 为当前项目安装 git hook

**步骤**：
1. 确认当前目录是 git 仓库（检查 `.git/` 存在）
2. 创建 `.cc-context/` 目录
3. 将 `~/.claude/skills/cc-context/scripts/post-commit.sh` 复制到 `.git/hooks/post-commit`
4. 给 hook 脚本添加执行权限：`chmod +x .git/hooks/post-commit`
5. 创建 `.cc-context/.cc-context-config.json`，记录项目配置
6. 创建空的 `.cc-context/MASTER-INDEX.md`
7. 提示安装成功

**配置文件内容**：
```json
{
  "project_name": "{当前目录名}",
  "project_path": "{当前目录绝对路径}",
  "installed_at": "{当前时间}",
  "skill_version": "1.0.0"
}
```

执行时调用 `~/.claude/skills/cc-context/scripts/install-hook.sh`。

---

### `/cc-save` — 手动保存当前对话上下文

**步骤**：
1. 获取当前 commit hash（8位）：`git rev-parse --short=8 HEAD`
2. 检查工作区状态：`git status --porcelain`，若 dirty 则在 hash 后追加 `-dirty`
3. 确定文件名：`context-{hash}.md`
4. 若该文件已存在，追加新内容；不存在则新建
5. 写入当前对话摘要（格式见 `references/context-format.md`）
6. 调用 `/cc-index-generate` 生成/更新索引
7. 提示保存成功，显示文件路径

**你需要主动总结的内容**：
- 本次开发目标
- 已完成的工作（具体文件和功能）
- 遇到的问题及解决方案
- 关键技术决策（选了什么方案，为什么）
- 下一步计划

---

### `/cc-index-generate` — 生成/更新关键词索引（内部指令）

**输入**：context 文件路径、对应的 commit hash

**步骤**：
1. 读取对应的 `context-{hash}.md`
2. 执行 `git log -1 --format="%H %s" {hash}` 获取 commit 信息
3. 执行 `git diff-tree --no-commit-id -r --name-only {hash}` 获取修改文件列表
4. 提炼关键词（技术栈、功能模块、文件路径、问题与方案、决策记录）
5. 写入 `index-{hash}.md`（格式见 `references/index-format.md`）
6. 将该版本条目追加到 `MASTER-INDEX.md`

---

### `/cc-search [关键词]` — 搜索历史索引

**步骤**：
1. 读取 `.cc-context/MASTER-INDEX.md`
2. 在关键词列表中匹配用户输入的关键词（模糊匹配）
3. 返回匹配的版本列表，格式：
   ```
   找到 {N} 个相关版本：
   - {hash}（{时间}）：{摘要} | 匹配关键词：[{keywords}]
   ```
4. 询问是否加载某个版本的完整上下文

---

### `/cc-show [hash]` — 显示特定版本上下文

**步骤**：
1. 读取 `.cc-context/context-{hash}.md`
2. 读取 `.cc-context/index-{hash}.md`
3. 格式化输出版本信息、关键词、上下文摘要
4. 可选：执行 `git show --stat {hash}` 显示该版本的代码变更

---

### `/cc-link [关键词]` — 关联多版本相关内容

**步骤**：
1. 搜索所有版本的索引，找到包含该关键词的版本
2. 将多个版本中涉及该关键词的内容片段汇总呈现
3. 展示该话题的演进脉络（时间线格式）

---

### `/cc-register` — 注册当前项目到全局索引

**步骤**：
1. 检查 `~/.cc-global-index/` 目录是否存在，不存在则创建
2. 读取当前项目的 `.cc-context/.cc-context-config.json`
3. 更新 `~/.cc-global-index/projects.json`，追加当前项目条目
4. 将当前项目的 `MASTER-INDEX.md` 内容摘要追加到 `~/.cc-global-index/global-index.md`
5. 提示注册成功

---

### `/cc-status` — 查看当前项目 cc-context 状态

**输出内容**：
- 是否安装了 git hook
- `.cc-context/` 中的版本数量
- 最近 3 个版本的 hash 和时间
- MASTER-INDEX.md 中的关键词数量统计

---

### 对话自然语言指令：`从历史查找 [关键词]`

当用户在对话中说「从历史查找 XXX」或「搜索历史中的 XXX」时：
1. 等同于执行 `/cc-search [关键词]`
2. 以对话方式呈现结果（而非代码块格式）
3. 主动询问是否需要加载相关上下文到当前会话

---

## MASTER-INDEX.md 格式

```markdown
# CC-Context Master Index
项目：{project_name}
最后更新：{timestamp}

---

## 版本索引

### {hash-1}
- 时间：{timestamp}
- Message：{commit message}
- 关键词：技术栈[...] 功能[...] 文件[...] 问题[...] 决策[...]
- 摘要：{一句话描述}

### {hash-2}
...

---

## 关键词汇总

| 关键词 | 出现版本 |
|--------|---------|
| FastAPI | a1b2c3d4, e5f6g7h8 |
| 用户认证 | a1b2c3d4 |
...
```

---

## 参考文档

- 上下文文件格式：`references/context-format.md`
- 索引文件格式：`references/index-format.md`
- 指令详细说明：`references/commands.md`
