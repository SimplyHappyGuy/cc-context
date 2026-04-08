#!/usr/bin/env bash
# post-commit.sh — cc-context git post-commit hook
# 在每次 git commit 后自动保存结构化原始素材
# 此脚本被复制到项目的 .git/hooks/post-commit

# 允许 hook 失败时不影响 git commit 流程
set +e

PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null)"
if [ -z "${PROJECT_DIR}" ]; then
  exit 0
fi

CC_CONTEXT_DIR="${PROJECT_DIR}/.cc-context"

# 若未安装 cc-context，静默退出
if [ ! -d "${CC_CONTEXT_DIR}" ]; then
  exit 0
fi

# 获取 commit 信息
COMMIT_HASH="$(git rev-parse --short=8 HEAD 2>/dev/null)"
COMMIT_FULL_HASH="$(git rev-parse HEAD 2>/dev/null)"
COMMIT_MSG="$(git log -1 --format="%s" 2>/dev/null)"
COMMIT_AUTHOR="$(git log -1 --format="%an" 2>/dev/null)"
COMMIT_TIME="$(git log -1 --format="%ci" 2>/dev/null)"

# 获取本次 commit 修改的文件列表
CHANGED_FILES="$(git diff-tree --no-commit-id -r --name-only HEAD 2>/dev/null)"

# 获取 diff 统计
DIFF_STAT="$(git diff-tree --no-commit-id -r --stat HEAD 2>/dev/null | tail -1)"

# 获取前一个 commit hash（用于关联版本）
PREV_HASH="$(git rev-parse --short=8 HEAD~1 2>/dev/null || echo "none")"

# 构建原始素材 JSON 文件
RAW_FILE="${CC_CONTEXT_DIR}/raw-${COMMIT_HASH}.json"

# 将文件列表转为 JSON 数组格式
FILES_JSON="$(echo "${CHANGED_FILES}" | awk 'BEGIN{printf "["} NR>1{printf ","} {printf "\"%s\"", $0} END{print "]"}')"

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

cat > "${RAW_FILE}" <<EOF
{
  "schema_version": "1.0",
  "commit_hash": "${COMMIT_HASH}",
  "commit_full_hash": "${COMMIT_FULL_HASH}",
  "commit_message": "${COMMIT_MSG}",
  "commit_author": "${COMMIT_AUTHOR}",
  "commit_time": "${COMMIT_TIME}",
  "saved_at": "${TIMESTAMP}",
  "prev_hash": "${PREV_HASH}",
  "diff_stat": "${DIFF_STAT}",
  "changed_files": ${FILES_JSON},
  "status": "pending"
}
EOF

# 静默退出（不影响终端输出）
exit 0
