# Claude Code + OpenRouter — Setup Windows

Script d'installation automatique de Claude Code avec OpenRouter et Ollama Cloud sur Windows.

## 🚀 Installation en 30 secondes

1. **Ouvrir PowerShell** (pas en administrateur, PowerShell normal)
   - `Win + R` → taper `powershell` → Entrée

2. **Copier-coller ces 2 lignes** :
   ```powershell
   cd $env:USERPROFILE\Downloads
   Invoke-WebRequest -Uri "https://raw.githubusercontent.com/andypaypow/claude-code-setup/main/setup-claude-code-liam.ps1" -OutFile setup.ps1
   powershell -ExecutionPolicy Bypass -File setup.ps1
   ```

3. **Redémarrer ta session** (déconnexion/reconnexion) ou ouvrir un nouveau terminal.

4. **Ouvrir Git Bash** et lancer :
   ```bash
   cc
   ```

## ⚠️ Clé OpenRouter provisoire

Le script inclut une **clé OpenRouter temporaire**. Pour utiliser ta propre clé :

1. Va sur https://openrouter.ai/keys et crée une clé
2. Modifie le fichier `C:\Users\%USERNAME%\.claude-code-router\config.json`
3. Cherche `"api_key": "sk-or-v1-..."` dans le bloc `"name": "openrouter"` et remplace par ta clé

## 📋 Ce qui est installé

| Outil | Description |
|-------|-------------|
| **Git Bash** (PortableGit) | Terminal bash sur Windows |
| **Claude Code** | L'IDE IA d'Anthropic (npm global) |
| **claude-code-router** (ccr) | Routeur multi-providers |
| **Script `cc`** | Lanceur avec menu interactif |

## 🌐 Modèles disponibles

### OpenRouter 🆓 Gratuits
- `cc owl` — owl-alpha (agentic, 1M ctx)
- `cc q3c` — Qwen3 Coder free (code, 1M ctx)
- `cc nu` — Nemotron 3 Ultra (reasoning, 1M ctx)
- `cc g4f` — Gemma 4 31B (tools, 262K ctx)
- `cc nno` — Nemotron Nano Omni (multimodal, 256K ctx)
- `cc orf` — OpenRouter auto-routing
- `cc glm4a` — GLM-4.5 Air (agent, 131K ctx)

### OpenRouter 💰 Payants
- `cc ds4f` — DeepSeek V4 Flash ($0.09/M)
- `cc dp4` — DeepSeek V4 Pro ($0.43/M)
- `cc q3p` — Qwen 3.5 Plus ($0.30/M)
- `cc qcp` — Qwen3 Coder Plus ($0.65/M)
- `cc s4` — Claude Sonnet 4 ($3.00/M)
- `cc k27` — Kimi K2.7 Code ($0.75/M)
- `cc glm51` — GLM-5.1 ($0.98/M)

### ☁️ Ollama Cloud (via VPS)
- `cc g52` — GLM-5.2 (long horizon)
- `cc d` — DeepSeek V4 Pro (code pur)
- `cc qc` — Qwen3 Coder 480B (agentic)
- `cc mx` — MiniMax M2.7 (rapide)

## 🛠️ Dépannage

- **`cc` → commande introuvable** : redémarre ta session Windows
- **Erreur 401 OpenRouter** : vérifie ta clé API sur https://openrouter.ai/keys
- **ccr ne démarre pas** : `ccr start` dans Git Bash
- **Ollama Cloud inaccessible** : vérifie que le VPS est joignable via Tailscale

---
🤖 Généré avec [Claude Code](https://claude.com/claude-code)
