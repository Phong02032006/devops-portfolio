#!/usr/bin/env bash
# Thay OWNER bằng tên GitHub của bạn (viết thường). Dùng: ./scripts/set-owner.sh ten-github
set -euo pipefail
OWNER=$(echo "${1:?Cần truyền tên GitHub}" | tr '[:upper:]' '[:lower:]')
grep -rl 'OWNER' k8s argocd | xargs sed -i.bak "s/OWNER/${OWNER}/g"
find . -name '*.bak' -delete
echo "Đã thay OWNER -> ${OWNER}"
