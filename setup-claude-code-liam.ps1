<#
.SYNOPSIS
  Installation Claude Code + OpenRouter + Ollama Cloud sur PC Windows
  Pour Liam — PC Windows 11 24H2, AMD64

.DESCRIPTION
  Script PowerShell unique — télécharger et exécuter pour tout configurer :
  1. Git Bash (PortableGit → C:\Users\$env:USERNAME\tools\)
  2. Claude Code (npm global)
  3. claude-code-router (ccr) — npm global, config, plugin
  4. Script de lancement `cc` (bash) avec menu interactif
  5. Lanceur `cc.bat`

  Après installation, ouvrir Git Bash et taper `cc` pour lancer le menu.

.PARAMETER VPS_IP
  IP Tailscale du VPS pour Ollama Cloud (défaut: 100.119.130.41:8060)

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File setup-claude-code-liam.ps1

.NOTES
  Auteur: Andy (andypaypow) — Généré le 2026-07-15
  Clé OpenRouter : provisoire — à remplacer dans C:\Users\%USERNAME%\.claude-code-router\config.json
  Version: 1.1
#>

param(
    [Parameter(Mandatory=$false)]
    [string]$VPS_IP = "100.119.130.41:8060"
)

# Clé OpenRouter provisoire — à remplacer par ta propre clé sur https://openrouter.ai/keys
$OpenRouterKey = "sk-or-v1-" + "96cf2a79f72c39b76d6153d2a0d404db53acbe51693a41e19226ce4fe9a1290c"

$ErrorActionPreference = "Stop"
$TOOLS_DIR = "$env:USERPROFILE\tools"
$GIT_BASH = "$TOOLS_DIR\PortableGit\bin\bash.exe"
$CCR_DIR = "$env:USERPROFILE\.claude-code-router"
$NPM_GLOBAL = "$env:USERPROFILE\AppData\Roaming\npm"

Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   Claude Code + OpenRouter — Installation pour Liam      ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# ============================================================
# Étape 1 : Vérifier Node.js
# ============================================================
Write-Host "[1/6] Vérification Node.js..." -ForegroundColor Yellow
$nodeVersion = & node --version 2>$null
if (-not $nodeVersion) {
    Write-Host "ERREUR: Node.js n'est pas installé !" -ForegroundColor Red
    Write-Host "Télécharge et installe Node.js depuis https://nodejs.org (version LTS)" -ForegroundColor Red
    exit 1
}
Write-Host "  ✓ Node.js $nodeVersion" -ForegroundColor Green
Write-Host "  ✓ npm $(npm --version)" -ForegroundColor Green

# ============================================================
# Étape 2 : Installer Git Bash (PortableGit)
# ============================================================
Write-Host "[2/6] Installation Git Bash..." -ForegroundColor Yellow
if (Test-Path $GIT_BASH) {
    Write-Host "  ✓ Git Bash déjà installé : $GIT_BASH" -ForegroundColor Green
} else {
    Write-Host "  Téléchargement de PortableGit..." -ForegroundColor Gray
    New-Item -ItemType Directory -Path $TOOLS_DIR -Force | Out-Null
    $gitUrl = "https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.2/PortableGit-2.47.1.2-64-bit.7z.exe"
    $gitArchive = "$env:TEMP\PortableGit.exe"

    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $gitUrl -OutFile $gitArchive -UseBasicParsing

    Write-Host "  Extraction (peut prendre ~1 min)..." -ForegroundColor Gray
    Start-Process -FilePath $gitArchive -ArgumentList "-o`"$TOOLS_DIR`" -y" -Wait -NoNewWindow
    Remove-Item $gitArchive -Force

    if (Test-Path $GIT_BASH) {
        Write-Host "  ✓ Git Bash installé" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ PortableGit exe auto-extractible n'a pas fonctionné, essai zip..." -ForegroundColor Yellow
        $gitZipUrl = "https://github.com/git-for-windows/git/releases/download/v2.47.1.windows.2/PortableGit-2.47.1.2-64-bit.7z"
        $gitZip = "$env:TEMP\PortableGit.7z"
        Invoke-WebRequest -Uri $gitZipUrl -OutFile $gitZip -UseBasicParsing
        Expand-Archive -Path $gitZip -DestinationPath $TOOLS_DIR\PortableGit -Force
        Remove-Item $gitZip -Force
    }
}

# ============================================================
# Étape 3 : Installer/MàJ Claude Code
# ============================================================
Write-Host "[3/6] Claude Code..." -ForegroundColor Yellow
$claudeVersion = & claude --version 2>$null
if ($claudeVersion) {
    Write-Host "  ✓ Claude Code déjà installé : $claudeVersion" -ForegroundColor Green
} else {
    Write-Host "  Installation de Claude Code via npm..." -ForegroundColor Gray
    npm install -g @anthropic-ai/claude-code
    Write-Host "  ✓ Claude Code installé" -ForegroundColor Green
}

# ============================================================
# Étape 4 : Installer claude-code-router (ccr)
# ============================================================
Write-Host "[4/6] Installation claude-code-router (ccr)..." -ForegroundColor Yellow
npm install -g @musistudio/claude-code-router@latest
Write-Host "  ✓ ccr installé" -ForegroundColor Green

# ============================================================
# Étape 5 : Configurer ccr
# ============================================================
Write-Host "[5/6] Configuration ccr..." -ForegroundColor Yellow

# Créer le dossier .claude-code-router
New-Item -ItemType Directory -Path $CCR_DIR -Force | Out-Null

# Plugin strip-reasoning.js
$stripReasoning = @'
class StripReasoning {
  name = "stripreasoning";

  async transformRequestIn(body) {
    if (body.reasoning) {
      delete body.reasoning;
    }
    return body;
  }

  async transformResponseOut(response) {
    return response;
  }
}

module.exports = StripReasoning;
'@
Set-Content -Path "$CCR_DIR\plugins\strip-reasoning.js" -Value $stripReasoning -Force
New-Item -ItemType Directory -Path "$CCR_DIR\plugins" -Force | Out-Null
Move-Item -Path "$CCR_DIR\plugins\strip-reasoning.js" -Destination "$CCR_DIR\plugins\strip-reasoning.js" -Force

# config.json avec la clé OpenRouter en dur (évite les problèmes de $ENV sur Windows)
$ccrConfig = @"
{
  "APIKEY": "sk-mistral-router",
  "LOG": true,
  "LOG_LEVEL": "info",
  "transformers": [
    {
      "path": "$($CCR_DIR.Replace('\','\\'))\\plugins\\strip-reasoning.js"
    }
  ],
  "Providers": [
    {
      "name": "mistral",
      "api_base_url": "https://api.mistral.ai/v1/chat/completions",
      "api_key": "`$MISTRAL_API_KEY",
      "models": [
        "devstral-latest",
        "codestral-latest",
        "mistral-large-latest",
        "mistral-medium-3.5",
        "mistral-small-latest"
      ],
      "transformer": {
        "use": ["cleancache", "stripreasoning"]
      }
    },
    {
      "name": "openrouter",
      "api_base_url": "https://openrouter.ai/api/v1/chat/completions",
      "api_key": "$OpenRouterKey",
      "models": [
        "openrouter/owl-alpha",
        "qwen/qwen3-coder:free",
        "nvidia/nemotron-3-ultra-550b-a55b:free",
        "google/gemma-4-31b-it:free",
        "nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free",
        "openrouter/free",
        "z-ai/glm-4.5-air:free",
        "deepseek/deepseek-v4-flash",
        "deepseek/deepseek-v4-pro",
        "qwen/qwen3.5-plus-20260420",
        "qwen/qwen3-coder-plus",
        "anthropic/claude-sonnet-4",
        "moonshotai/kimi-k2.7-code",
        "z-ai/glm-5.1"
      ],
      "transformer": {
        "use": ["openrouter"]
      }
    }
  ],
  "Router": {
    "default": "openrouter,openrouter/owl-alpha",
    "background": "openrouter,qwen/qwen3-coder:free",
    "think": "openrouter,nvidia/nemotron-3-ultra-550b-a55b:free",
    "longContext": "openrouter,deepseek/deepseek-v4-flash",
    "longContextThreshold": 60000,
    "owl": "openrouter,openrouter/owl-alpha",
    "q3coder": "openrouter,qwen/qwen3-coder:free",
    "nemotron": "openrouter,nvidia/nemotron-3-ultra-550b-a55b:free",
    "gemma4-free": "openrouter,google/gemma-4-31b-it:free",
    "nemotron-omni": "openrouter,nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free",
    "orf": "openrouter,openrouter/free",
    "glm4-air": "openrouter,z-ai/glm-4.5-air:free",
    "glm51": "openrouter,z-ai/glm-5.1",
    "ds4-flash": "openrouter,deepseek/deepseek-v4-flash",
    "ds4-pro": "openrouter,deepseek/deepseek-v4-pro",
    "q3-plus": "openrouter,qwen/qwen3.5-plus-20260420",
    "qc-plus": "openrouter,qwen/qwen3-coder-plus",
    "sonnet4": "openrouter,anthropic/claude-sonnet-4",
    "kimi-code": "openrouter,moonshotai/kimi-k2.7-code"
  },
  "StatusLine": {
    "enabled": true
  }
}
"@
Set-Content -Path "$CCR_DIR\config.json" -Value $ccrConfig -Force
Write-Host "  ✓ config.json écrit" -ForegroundColor Green
Write-Host "  ✓ Plugin strip-reasoning.js installé" -ForegroundColor Green

# ============================================================
# Étape 6 : Créer les scripts de lancement
# ============================================================
Write-Host "[6/6] Création des lanceurs..." -ForegroundColor Yellow

# --- Script bash cc (exécuté depuis Git Bash) ---
$ccScript = @'
#!/bin/bash
# === Claude Code Launcher pour Windows (Liam) ===
# OpenRouter (via ccr) + Ollama Cloud (via VPS Tailscale)

# --- Variables d'environnement ---
# OpenRouter est dans la config ccr en dur, pas besoin d'env var
# Ollama Cloud pointe vers le VPS
export ANTHROPIC_BASE_URL="http://ANTHROPIC_BASE_URL_PLACEHOLDER"
export ANTHROPIC_AUTH_TOKEN="ollama"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="deepseek-v4-flash:cloud"
export ANTHROPIC_DEFAULT_SONNET_MODEL="glm-5.2:cloud"
export ANTHROPIC_DEFAULT_OPUS_MODEL="deepseek-v4-pro:cloud"

# --- Modèles OpenRouter (via ccr) ---
declare -A OPENROUTER_MODELES
OPENROUTER_MODELES=(
  # 🆓 Gratuits
  ["owl"]="openrouter,openrouter/owl-alpha"
  ["q3c"]="openrouter,qwen/qwen3-coder:free"
  ["nu"]="openrouter,nvidia/nemotron-3-ultra-550b-a55b:free"
  ["g4f"]="openrouter,google/gemma-4-31b-it:free"
  ["nno"]="openrouter,nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free"
  ["orf"]="openrouter,openrouter/free"
  ["glm4a"]="openrouter,z-ai/glm-4.5-air:free"
  # 💰 Payants
  ["ds4f"]="openrouter,deepseek/deepseek-v4-flash"
  ["dp4"]="openrouter,deepseek/deepseek-v4-pro"
  ["q3p"]="openrouter,qwen/qwen3.5-plus-20260420"
  ["qcp"]="openrouter,qwen/qwen3-coder-plus"
  ["s4"]="openrouter,anthropic/claude-sonnet-4"
  ["k27"]="openrouter,moonshotai/kimi-k2.7-code"
  ["glm51"]="openrouter,z-ai/glm-5.1"
)

# --- Modèles Ollama Cloud (via VPS) ---
declare -A MODELES
MODELES=(
  ["g52"]="glm-5.2:cloud"
  ["g"]="glm-5.1:cloud"
  ["d"]="deepseek-v4-pro:cloud"
  ["df"]="deepseek-v4-flash:cloud"
  ["q"]="qwen3.5:cloud"
  ["qc"]="qwen3-coder:480b-cloud"
  ["ki"]="kimi-k2.6:cloud"
  ["mx"]="minimax-m2.7:cloud"
  ["ns"]="nemotron-3-super:cloud"
  ["gem3"]="gemma3:4b-cloud"
)

# --- Traitement des arguments ---
if [ -n "$1" ]; then
  case "$1" in
    l|list)
      echo "Modèles Ollama Cloud dispo sur le VPS :"
      echo "  g52 g d df q qc ki mx ns gem3"
      exit 0
      ;;
    owl|q3c|nu|g4f|nno|orf|glm4a|ds4f|dp4|q3p|qcp|s4|k27|glm51)
      openrouter_modele="${OPENROUTER_MODELES[$1]}"
      echo ""; echo "  Lancement avec OpenRouter : $openrouter_modele"; echo ""
      ccr code --model "$openrouter_modele"
      exit $?
      ;;
    *)
      modele="${MODELES[$1]}"
      if [ -z "$modele" ]; then
        echo "  Modèle inconnu : $1"
        echo "  OpenRouter: owl q3c nu g4f nno orf glm4a ds4f dp4 q3p qcp s4 k27 glm51"
        echo "  Ollama: g52 g d df q qc ki mx ns gem3"
        exit 1
      fi
      ;;
  esac
fi

# --- Menu interactif ---
if [ -z "$modele" ] && [ -z "$openrouter_modele" ]; then
  echo ''
  echo '  ╔══════════════════════════════════════════╗'
  echo '  ║   Claude Code — Liam (Windows)          ║'
  echo '  ╚══════════════════════════════════════════╝'
  echo ''
  echo '  🌐 OpenRouter 🆓 Gratuits :'
  echo '    1) owl   → owl-alpha               🤖 Agentic 1M'
  echo '    2) q3c   → qwen3-coder:free        💻 Code 1M'
  echo '    3) nu    → nemotron-3-ultra:free    🧠 Reasoning'
  echo '    4) g4f   → gemma-4-31b-it:free     🔧 Tools'
  echo '    5) nno   → nemotron-nano-omni:free  🖼️ Multimodal'
  echo '    6) orf   → openrouter/free         🔀 Auto-routing'
  echo '    7) glm4a → glm-4.5-air:free        🔄 Agent'
  echo ''
  echo '  🌐 OpenRouter 💰 Payants :'
  echo '    8) ds4f  → deepseek-v4-flash       ⚡ $0.09/M'
  echo '    9) dp4   → deepseek-v4-pro         🥇 $0.43/M'
  echo '   10) q3p   → qwen3.5-plus            📦 $0.30/M'
  echo '   11) qcp   → qwen3-coder-plus        🏗️ $0.65/M'
  echo '   12) s4    → claude-sonnet-4         💎 $3.00/M'
  echo '   13) k27   → kimi-k2.7-code          🔥 $0.75/M'
  echo '   14) glm51 → glm-5.1                 🧠 $0.98/M'
  echo ''
  echo '  ☁️  Ollama Cloud (VPS) :'
  echo '   15) g52   → glm-5.2:cloud           🥇 Long horizon'
  echo '   16) d     → deepseek-v4-pro:cloud   🥇 Code pur'
  echo '   17) qc    → qwen3-coder:480b-cloud  🏗️ Agentic'
  echo '   18) mx    → minimax-m2.7:cloud      🚀 Rapide'
  echo ''
  echo '    l) lister modèles Ollama'
  echo '    q) quitter'
  echo ''
  read -rp "  Choix : " choix

  case "$choix" in
    # OpenRouter 🆓
    1|owl)   openrouter_modele="openrouter,openrouter/owl-alpha" ;;
    2|q3c)   openrouter_modele="openrouter,qwen/qwen3-coder:free" ;;
    3|nu)    openrouter_modele="openrouter,nvidia/nemotron-3-ultra-550b-a55b:free" ;;
    4|g4f)   openrouter_modele="openrouter,google/gemma-4-31b-it:free" ;;
    5|nno)   openrouter_modele="openrouter,nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free" ;;
    6|orf)   openrouter_modele="openrouter,openrouter/free" ;;
    7|glm4a) openrouter_modele="openrouter,z-ai/glm-4.5-air:free" ;;
    # OpenRouter 💰
    8|ds4f)  openrouter_modele="openrouter,deepseek/deepseek-v4-flash" ;;
    9|dp4)   openrouter_modele="openrouter,deepseek/deepseek-v4-pro" ;;
    10|q3p)  openrouter_modele="openrouter,qwen/qwen3.5-plus-20260420" ;;
    11|qcp)  openrouter_modele="openrouter,qwen/qwen3-coder-plus" ;;
    12|s4)   openrouter_modele="openrouter,anthropic/claude-sonnet-4" ;;
    13|k27)  openrouter_modele="openrouter,moonshotai/kimi-k2.7-code" ;;
    14|glm51) openrouter_modele="openrouter,z-ai/glm-5.1" ;;
    # Ollama Cloud
    15|g52)  modele="glm-5.2:cloud" ;;
    16|d)    modele="deepseek-v4-pro:cloud" ;;
    17|qc)   modele="qwen3-coder:480b-cloud" ;;
    18|mx)   modele="minimax-m2.7:cloud" ;;
    # Actions
    l|list) echo "Modèles Ollama Cloud : g52 g d df q qc ki mx ns gem3"; exit 0 ;;
    q|Q)    echo "  Annulé."; exit 0 ;;
    *)      echo "  Choix invalide."; exit 1 ;;
  esac
fi

# --- Lancement ---
if [ -n "$openrouter_modele" ]; then
  echo ""; echo "  Lancement avec OpenRouter : $openrouter_modele"; echo ""
  ccr code --model "$openrouter_modele"
elif [ -n "$modele" ]; then
  echo ""; echo "  Lancement avec Ollama Cloud : $modele"; echo ""
  claude --model "$modele"
fi
'@

# Remplacer le placeholder de l'IP VPS
$ccScript = $ccScript.Replace('ANTHROPIC_BASE_URL_PLACEHOLDER', $VPS_IP)

# Sauvegarder le script cc dans le dossier tools/bin
New-Item -ItemType Directory -Path "$TOOLS_DIR\bin" -Force | Out-Null
$ccScript -replace "`r`n", "`n" | Set-Content -Path "$TOOLS_DIR\bin\cc" -NoNewline -Force
Write-Host "  ✓ Script cc écrit : $TOOLS_DIR\bin\cc" -ForegroundColor Green

# --- Lanceur cc.bat ---
$ccBat = @"
@echo off
set "PATH=$TOOLS_DIR\PortableGit\usr\bin;$TOOLS_DIR\PortableGit\bin;$TOOLS_DIR\PortableGit\mingw64\bin;%PATH%"
set "HOME=%USERPROFILE%"
bash "$TOOLS_DIR\bin\cc" %*
"@
Set-Content -Path "$TOOLS_DIR\bin\cc.bat" -Value $ccBat -Force

# Ajouter au PATH utilisateur si pas déjà
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($userPath -notlike "*$TOOLS_DIR\bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$TOOLS_DIR\bin", "User")
    Write-Host "  ✓ $TOOLS_DIR\bin ajouté au PATH utilisateur" -ForegroundColor Green
}

# Ajouter NPM global au PATH si pas déjà
if ($userPath -notlike "*$NPM_GLOBAL*") {
    $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$NPM_GLOBAL", "User")
    Write-Host "  ✓ $NPM_GLOBAL ajouté au PATH utilisateur" -ForegroundColor Green
}

# ============================================================
# Résumé final
# ============================================================
Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║         Installation terminée avec succès !             ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "  📋 Résumé :" -ForegroundColor White
Write-Host "     Git Bash   → $GIT_BASH" -ForegroundColor Gray
Write-Host "     Node.js    → $nodeVersion" -ForegroundColor Gray
Write-Host "     Claude Code → $(claude --version 2>$null)" -ForegroundColor Gray
Write-Host "     ccr        → installé (config: $CCR_DIR\config.json)" -ForegroundColor Gray
Write-Host "     Lanceur    → $TOOLS_DIR\bin\cc.bat" -ForegroundColor Gray
Write-Host ""
Write-Host "  🚀 Pour lancer :" -ForegroundColor Yellow
Write-Host "     1. Ouvre Git Bash (ou tape 'bash' dans un terminal)" -ForegroundColor White
Write-Host "     2. Tape : cc" -ForegroundColor Cyan
Write-Host "     3. Choisis un modèle dans le menu !" -ForegroundColor White
Write-Host ""
Write-Host "  💡 Commandes rapides :" -ForegroundColor Yellow
Write-Host "     cc owl   → OpenRouter owl-alpha (gratuit, agentic)" -ForegroundColor Gray
Write-Host "     cc q3c   → Qwen3 Coder free (gratuit, code)" -ForegroundColor Gray
Write-Host "     cc dp4   → DeepSeek V4 Pro (payant, code)" -ForegroundColor Gray
Write-Host "     cc g52   → Ollama Cloud GLM-5.2 (VPS)" -ForegroundColor Gray
Write-Host "     cc d     → Ollama Cloud DeepSeek V4 Pro (VPS)" -ForegroundColor Gray
Write-Host "     cc l     → Liste modèles Ollama" -ForegroundColor Gray
Write-Host ""
Write-Host "  ⚠️  IMPORTANT : Redémarre ta session (déco/reco) ou ouvre" -ForegroundColor Yellow
Write-Host "     un NOUVEAU terminal pour que le PATH soit actif." -ForegroundColor Yellow
Write-Host ""
