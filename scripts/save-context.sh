#!/usr/bin/env bash
# save-context.sh — cc-context 手动保存核心脚本
# 用途：由 Claude Code 在处理 /cc-save 指令时调用，或由 Claude 内部调用
# 用法：bash ~/.claude/skills/cc-context/scripts/save-context.sh [--append]

set -e

PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null)"
if [ -z "${PROJECT_DIR}" ]; then
  echo "错误：当前目录不在 git 仓库中" >&2
  exit 1
fi

CC_CONTEXT_DIR="${PROJECT_DIR}/.cc-context"

if [ ! -d "${CC_CONTEXT_DIR}" ]; then
  echo "错误：未找到 .cc-context/ 目录，请先执行 /cc-install" >&2
  exit 1
fi

# 获取版本号
COMMIT_HASH="$(git rev-parse --short=8 HEAD 2>/dev/null)"
IS_DIRTY="$(git status --porcelain 2>/dev/null)"
if [ -n "${IS_DIRTY}" ]; then
  VERSION="${COMMIT_HASH}-dirty"
else
  VERSION="${COMMIT_HASH}"
fi

CONTEXT_FILE="${CC_CONTEXT_DIR}/context-${VERSION}.md"
TIMESTAMP="$(date "+%Y-%m-%d %H:%M")"

# 输出供 Claude 使用的环境信息（Claude 读取后完成写入）
echo "CC_CONTEXT_VERSION=${VERSION}"
echo "CC_CONTEXT_FILE=${CONTEXT_FILE}"
echo "CC_CONTEXT_TIMESTAMP=${TIMESTAMP}"
echo "CC_CONTEXT_DIR=${CC_CONTEXT_DIR}"
echo "CC_COMMIT_MSG=$(git log -1 --format="%s" 2>/dev/null)"
echo "CC_PREV_HASH=$(git rev-parse --short=8 HEAD~1 2>/dev/null || echo "none")"
echo "CC_CHANGED_FILES=$(git diff-tree --no-commit-id -r --name-only HEAD 2>/dev/null | tr '\n' ',' | sed 's/,$//')"

# 检查文件是否已存在
if [ -f "${CONTEXT_FILE}" ]; then
  echo "CC_FILE_EXISTS=true"
else
  echo "CC_FILE_EXISTS=false"
fi
