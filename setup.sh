#!/usr/bin/env bash
set -e

echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║  ⚡ AI Workbench — Setup                           ║"
echo "║  Ollama + Open WebUI + Claude Code (local & cloud) ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

# ─── Step 1: Start Docker services ───
echo "🐳 Starting Ollama + Open WebUI..."
docker compose up -d

echo "⏳ Waiting for Ollama to be healthy..."
until curl -sf http://localhost:11434/api/tags > /dev/null 2>&1; do
  sleep 2
  printf "."
done
echo " ✓"

# ─── Step 2: Install Claude Code if not present ───
if ! command -v claude &> /dev/null; then
  echo ""
  echo "📦 Installing Claude Code..."
  curl -fsSL https://claude.ai/install.sh | sh
  echo "✓ Claude Code installed"
else
  echo "✓ Claude Code already installed ($(claude --version 2>/dev/null || echo 'unknown version'))"
fi

# ─── Step 3: Add shell aliases ───
SHELL_RC=""
if [ -f "$HOME/.zshrc" ]; then
  SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
  SHELL_RC="$HOME/.bashrc"
fi

ALIAS_MARKER="# === AI Workbench: Claude Code aliases ==="

if [ -n "$SHELL_RC" ]; then
  if ! grep -q "$ALIAS_MARKER" "$SHELL_RC" 2>/dev/null; then
    echo "" >> "$SHELL_RC"
    echo "$ALIAS_MARKER" >> "$SHELL_RC"
    echo '# Cloud: uses your Anthropic subscription (best quality)' >> "$SHELL_RC"
    echo 'alias claude-cloud="claude"' >> "$SHELL_RC"
    echo '' >> "$SHELL_RC"
    echo '# Local: uses Ollama (free, private, offline)' >> "$SHELL_RC"
    echo 'alias claude-local='"'"'ANTHROPIC_AUTH_TOKEN=ollama ANTHROPIC_API_KEY="" ANTHROPIC_BASE_URL=http://localhost:11434 claude'"'"'' >> "$SHELL_RC"
    echo "# === End AI Workbench ===" >> "$SHELL_RC"
    echo ""
    echo "✓ Added aliases to $SHELL_RC"
    echo "  Run: source $SHELL_RC"
  else
    echo "✓ Aliases already configured in $SHELL_RC"
  fi
else
  echo ""
  echo "⚠ Could not find .zshrc or .bashrc. Add these aliases manually:"
  echo ""
  echo '  alias claude-cloud="claude"'
  echo '  alias claude-local='"'"'ANTHROPIC_AUTH_TOKEN=ollama ANTHROPIC_API_KEY="" ANTHROPIC_BASE_URL=http://localhost:11434 claude'"'"''
fi

# ─── Done ───
echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║  ✅ Everything is ready!                           ║"
echo "║                                                    ║"
echo "║  🌐 Open WebUI:   http://localhost:3000            ║"
echo "║     → Go to Admin > Settings > Connections         ║"
echo "║     → Set Ollama URL: http://ollama:11434          ║"
echo "║     → Download models from the model selector      ║"
echo "║                                                    ║"
echo "║  💻 Claude Code:                                   ║"
echo "║     claude              → Anthropic cloud (paid)   ║"
echo "║     claude-cloud        → same as above            ║"
echo "║     claude-local --model gemma3:12b  → free local  ║"
echo "║                                                    ║"
echo "║  🔄 Switch models INSIDE a session:                ║"
echo "║     /model claude-sonnet-4-20250514  → cloud       ║"
echo "║     /model gemma3:12b                → local       ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""