#!/usr/bin/env bash
# install-hook.sh — 为当前项目安装 cc-context git hook
# 用法：在项目根目录执行 bash ~/.claude/skills/cc-context/scripts/install-hook.sh

set -e

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_DIR="$(pwd)"
CC_CONTEXT_DIR="${PROJECT_DIR}/.cc-context"
GIT_HOOKS_DIR="${PROJECT_DIR}/.git/hooks"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info()  { echo -e "${GREEN}[cc-context]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[cc-context]${NC} $1"; }
log_error() { echo -e "${RED}[cc-context]${NC} $1"; }

# 检查是否在 git 仓库中
if [ ! -d "${PROJECT_DIR}/.git" ]; then
  log_error "当前目录不是 git 仓库，请在项目根目录执行此脚本。"
  exit 1
fi

log_info "开始为项目安装 cc-context..."
log_info "项目路径：${PROJECT_DIR}"

# 创建 .cc-context 目录
if [ ! -d "${CC_CONTEXT_DIR}" ]; then
  mkdir -p "${CC_CONTEXT_DIR}"
  log_info "已创建 .cc-context/ 目录"
else
  log_warn ".cc-context/ 目录已存在，跳过创建"
fi

# 安装 post-commit hook
HOOK_SOURCE="${SKILL_DIR}/scripts/post-commit.sh"
HOOK_DEST="${GIT_HOOKS_DIR}/post-commit"

if [ ! -f "${HOOK_SOURCE}" ]; then
  log_error "找不到 hook 脚本：${HOOK_SOURCE}"
  exit 1
fi

if [ -f "${HOOK_DEST}" ]; then
  # 检查是否已安装过 cc-context hook
  if grep -q "cc-context" "${HOOK_DEST}" 2>/dev/null; then
    log_warn "cc-context hook 已安装，更新到最新版本..."
    cp "${HOOK_SOURCE}" "${HOOK_DEST}"
  else
    log_warn "检测到已存在其他 post-commit hook，将追加 cc-context 调用..."
    echo "" >> "${HOOK_DEST}"
    echo "# cc-context: 保存上下文原始素材" >> "${HOOK_DEST}"
    echo "bash ~/.claude/skills/cc-context/scripts/post-commit.sh" >> "${HOOK_DEST}"
  fi
else
  cp "${HOOK_SOURCE}" "${HOOK_DEST}"
fi

chmod +x "${HOOK_DEST}"
log_info "已安装 post-commit hook：${HOOK_DEST}"

# 创建项目配置文件
CONFIG_FILE="${CC_CONTEXT_DIR}/.cc-context-config.json"
PROJECT_NAME="$(basename "${PROJECT_DIR}")"
INSTALLED_AT="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

if [ ! -f "${CONFIG_FILE}" ]; then
  cat > "${CONFIG_FILE}" <<EOF
{
  "project_name": "${PROJECT_NAME}",
  "project_path": "${PROJECT_DIR}",
  "installed_at": "${INSTALLED_AT}",
  "skill_version": "1.0.0"
}
EOF
  log_info "已创建配置文件：${CONFIG_FILE}"
else
  log_warn "配置文件已存在，跳过创建"
fi

# 创建空的 MASTER-INDEX.md（如不存在）
MASTER_INDEX="${CC_CONTEXT_DIR}/MASTER-INDEX.md"
if [ ! -f "${MASTER_INDEX}" ]; then
  cat > "${MASTER_INDEX}" <<EOF
# CC-Context Master Index
项目：${PROJECT_NAME}
最后更新：${INSTALLED_AT}

---

## 版本索引

（暂无记录，下次 git commit 后将自动更新）

---

## 关键词汇总

| 关键词 | 出现版本 |
|--------|---------|
EOF
  log_info "已创建 MASTER-INDEX.md"
fi

# 添加 .cc-context 到 .gitignore（可选）
GITIGNORE="${PROJECT_DIR}/.gitignore"
if [ -f "${GITIGNORE}" ]; then
  if ! grep -q "\.cc-context/" "${GITIGNORE}" 2>/dev/null; then
    echo "" >> "${GITIGNORE}"
    echo "# cc-context 上下文存档（本地使用，不提交）" >> "${GITIGNORE}"
    echo ".cc-context/" >> "${GITIGNORE}"
    log_info "已将 .cc-context/ 添加到 .gitignore"
  fi
else
  log_warn "未找到 .gitignore，建议手动添加 .cc-context/ 到 .gitignore"
fi

echo ""
log_info "安装完成！"
echo ""
echo "  后续操作："
echo "  - 每次 git commit 后，hook 自动保存原始素材到 .cc-context/"
echo "  - 在 Claude Code 中执行 /cc-save 手动保存当前对话摘要"
echo "  - 执行 /cc-status 查看当前状态"
echo "  - 执行 /cc-search [关键词] 搜索历史上下文"
echo ""
