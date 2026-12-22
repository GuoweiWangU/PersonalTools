#!/usr/bin/env bash
set -euo pipefail

KIT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
TARGET_DIR="${1:-$HOME/.local/share/agy-powertools-src}"
PLUGIN_DIR="$HOME/.gemini/config/plugins/agy-powertools"
GEMINI_RULE="$HOME/.gemini/config/GEMINI.md"

echo "➜ 1. 获取官方 WhiteBr1ck/agy-powertools 源码到 $TARGET_DIR ..."
if [[ -d "$TARGET_DIR/.git" ]]; then
  cd "$TARGET_DIR"
  git reset --hard HEAD
  git clean -fd
  git fetch origin main
  git checkout -B main origin/main
else
  mkdir -p "$(dirname "$TARGET_DIR")"
  git clone --depth 1 https://github.com/WhiteBr1ck/agy-powertools.git "$TARGET_DIR"
  cd "$TARGET_DIR"
fi

echo "➜ 2. 应用后端精简补丁（Codex 线程发现/接续/保留原模型 + 防覆盖锁）..."
if git apply --check "$KIT_DIR/codex-resume-backend.patch" 2>/dev/null; then
  git apply "$KIT_DIR/codex-resume-backend.patch"
else
  echo "! 直接应用有微小偏移，尝试 3-way 合并..."
  git apply --3way "$KIT_DIR/codex-resume-backend.patch"
fi

echo "➜ 3. 安装 Agy Powertools 插件..."
sh ./install.sh

cat > "$PLUGIN_DIR/.agy-custom-patch.json" <<EOF
{
  "id": "codex-resume-backend-linux",
  "sourceRoot": "$KIT_DIR",
  "installedAt": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF

echo "➜ 4. 安装全局协作规则 GEMINI.md..."
mkdir -p "$(dirname "$GEMINI_RULE")"
if [[ ! -f "$GEMINI_RULE" ]]; then
  cp "$KIT_DIR/GEMINI.md" "$GEMINI_RULE"
  echo "  已写入 $GEMINI_RULE"
elif ! grep -q "agy-powertools_external" "$GEMINI_RULE"; then
  printf '\n' >> "$GEMINI_RULE"
  cat "$KIT_DIR/GEMINI.md" >> "$GEMINI_RULE"
  echo "  已追加到现有 $GEMINI_RULE"
else
  echo "  $GEMINI_RULE 已包含跨端规则，跳过"
fi

echo ""
echo "✓ 安装完成！接下来只需两步："
echo "  1. 重开一次 Antigravity"
echo "  2. 在 Powertools 设置 → 高级功能 中打开「子智能体 (Powertools)」，权限按需选 workspace-write"
