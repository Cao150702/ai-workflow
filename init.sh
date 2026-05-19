#!/usr/bin/env bash
set -uo pipefail

# AI Workflow Lite — 轻量级 AI 开发工作流部署脚本
# 用法: ./init.sh <目标项目路径>

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  echo "用法: ./init.sh <目标项目路径>"
  echo "示例: ./init.sh ~/my-project"
  exit 1
fi

if [ ! -d "$TARGET" ]; then
  echo -e "${CYAN}目标目录不存在，自动创建: $TARGET${NC}"
  mkdir -p "$TARGET" || { echo -e "${RED}创建失败${NC}"; exit 1; }
fi

TARGET="$(cd "$TARGET" && pwd)"

if [ "$TARGET" = "$SCRIPT_DIR" ]; then
  echo -e "${RED}错误: 目标不能和模板是同一个目录${NC}"
  exit 1
fi

if [ "$(ls -A "$TARGET" 2>/dev/null | grep -v '^.git$' | head -1)" ]; then
  echo -e "${CYAN}目标目录非空，将叠加到现有文件上。${NC}"
  read -p "继续？(y/N) " confirm
  if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "已取消。"
    exit 0
  fi
fi

echo ""
echo -e "${GREEN}=== AI Workflow Lite ===${NC}"
echo -e "${CYAN}目标: $TARGET${NC}"

# 复制核心文件
rsync -a "$SCRIPT_DIR/CLAUDE.md" "$TARGET/CLAUDE.md" 2>/dev/null || cp -f "$SCRIPT_DIR/CLAUDE.md" "$TARGET/CLAUDE.md"
rsync -a "$SCRIPT_DIR/NOTES.md"  "$TARGET/NOTES.md"  2>/dev/null || cp -f "$SCRIPT_DIR/NOTES.md"  "$TARGET/NOTES.md"

# .claude 目录
mkdir -p "$TARGET/.claude"
if [ -f "$SCRIPT_DIR/.claude/settings.json" ]; then
  rsync -a "$SCRIPT_DIR/.claude/settings.json" "$TARGET/.claude/settings.json" 2>/dev/null || \
    cp -f "$SCRIPT_DIR/.claude/settings.json" "$TARGET/.claude/settings.json"
fi

echo ""
echo -e "${GREEN}部署完成。${NC}"
echo ""
echo "  $TARGET/CLAUDE.md   — AI 行为规则（自动加载）"
echo "  $TARGET/NOTES.md    — 决策 + 进度 + 待办"
echo "  $TARGET/.claude/    — 权限配置"
echo ""
echo -e "${CYAN}cd $TARGET && claude${NC}"
