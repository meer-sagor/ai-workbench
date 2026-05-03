Write-Host ""
Write-Host "╔════════════════════════════════════════════════════╗"
Write-Host "║  ⚡ AI Workbench — Setup (Windows)                 ║"
Write-Host "║  Ollama + Open WebUI + Claude Code (local & cloud) ║"
Write-Host "╚════════════════════════════════════════════════════╝"
Write-Host ""

# Start Docker services
Write-Host "🐳 Starting Ollama + Open WebUI..."
docker compose up -d

Write-Host "⏳ Waiting for Ollama..."
do {
    Start-Sleep -Seconds 2
    Write-Host -NoNewline "."
} while (-not (Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -ErrorAction SilentlyContinue))
Write-Host " ✓"

# Install Claude Code if not present
try {
    $null = Get-Command claude -ErrorAction Stop
    Write-Host "✓ Claude Code already installed"
} catch {
    Write-Host "📦 Installing Claude Code..."
    irm https://claude.ai/install.ps1 | iex
    Write-Host "✓ Claude Code installed"
}

# Add PowerShell functions to profile
$profileDir = Split-Path $PROFILE
if (-not (Test-Path $profileDir)) { New-Item -ItemType Directory -Path $profileDir -Force | Out-Null }
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }

$marker = "# === AI Workbench: Claude Code functions ==="
if (-not (Select-String -Path $PROFILE -Pattern $marker -Quiet -ErrorAction SilentlyContinue)) {
    Add-Content $PROFILE ""
    Add-Content $PROFILE $marker
    Add-Content $PROFILE 'function claude-cloud { claude $args }'
    Add-Content $PROFILE 'function claude-local {'
    Add-Content $PROFILE '    $env:ANTHROPIC_AUTH_TOKEN = "ollama"'
    Add-Content $PROFILE '    $env:ANTHROPIC_API_KEY = ""'
    Add-Content $PROFILE '    $env:ANTHROPIC_BASE_URL = "http://localhost:11434"'
    Add-Content $PROFILE '    claude $args'
    Add-Content $PROFILE '    Remove-Item Env:ANTHROPIC_AUTH_TOKEN, Env:ANTHROPIC_API_KEY, Env:ANTHROPIC_BASE_URL -ErrorAction SilentlyContinue'
    Add-Content $PROFILE '}'
    Add-Content $PROFILE "# === End AI Workbench ==="
    Write-Host "✓ Added functions to PowerShell profile"
    Write-Host "  Run: . `$PROFILE"
} else {
    Write-Host "✓ Functions already in PowerShell profile"
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════╗"
Write-Host "║  ✅ Everything is ready!                           ║"
Write-Host "║                                                    ║"
Write-Host "║  🌐 Open WebUI:   http://localhost:3000            ║"
Write-Host "║     → Admin > Settings > Connections               ║"
Write-Host "║     → Set Ollama URL: http://ollama:11434          ║"
Write-Host "║                                                    ║"
Write-Host "║  💻 Claude Code:                                   ║"
Write-Host "║     claude                → Anthropic cloud        ║"
Write-Host "║     claude-local --model gemma3:12b  → free local  ║"
Write-Host "╚════════════════════════════════════════════════════╝"
Write-Host ""