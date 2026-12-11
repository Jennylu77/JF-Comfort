#!/bin/bash
# JF Comfort -> GitHub Pages 自动推送脚本
# 由每日 10:00 更新任务在校验通过后调用
# 设计原则：仓库未就绪/内容无变化时安全跳过，绝不阻断本地更新

set -e

BASE="C:/LSM' Work In JF/36-AI/行业内法规及舒适性咨询查询/seat-ai-observer-comfort"
DEPLOY="$BASE/github-pages-deploy"
SRC="$BASE/舒适性行业标准及最新动态跟踪.html"

# 1. 同步最新页面到部署目录（Pages 入口必须是 index.html）
cp "$SRC" "$DEPLOY/index.html"
cp "$BASE/jf-logo.svg" "$DEPLOY/jf-logo.svg"

cd "$DEPLOY"

# 2. 未配置远端则跳过（仓库未就绪时不阻断本地更新）
if ! git remote get-url origin >/dev/null 2>&1; then
  echo "[skip] 未配置 GitHub 远端，跳过推送（本地更新已完成）"
  exit 0
fi

# 3. 有变更才提交，避免空提交
git add index.html jf-logo.svg
if git diff --cached --quiet; then
  echo "[skip] 内容无变化，无需推送"
  exit 0
fi
git commit -m "JF Comfort auto update $(date '+%Y-%m-%d %H:%M')"

# 4. 推送到 GitHub，Pages 检测到 main 分支变化会自动重新发布
git push origin main
echo "[ok] 已推送到 GitHub，Pages 约 1-2 分钟后更新为最新版"
