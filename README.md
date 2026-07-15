# Claude Code + OpenRouter — Setup Windows pour Liam

## 🎯 Objectif

Ce guide configure ton PC pour qu'**Andy puisse se connecter à distance** et installer Claude Code avec OpenRouter. Le script automatique ne fonctionne pas encore → Andy va le faire lui-même.

---

## 📡 Étape 1 : Installer OpenSSH Server

**PowerShell en administrateur** (Win+R → `powershell` → **Ctrl+Shift+Entrée**) :

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service -Name sshd -StartupType 'Automatic'
New-NetFirewallRule -Name "OpenSSH-Server" -DisplayName "OpenSSH Server" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
Get-Service sshd | Format-List Name, Status
```

> ✅ Tu dois voir `Status : Running`. Ferme la fenêtre admin.

## 🔗 Étape 2 : Rejoindre le réseau Tailscale d'Andy

> ⚠️ **Avant cette étape, Andy doit t'inviter dans son réseau Tailscale.** Il va sur https://login.tailscale.com/admin → Users → Invite external user → il met ton email. Tu reçois un lien par email, tu cliques et tu acceptes.

Une fois l'invitation acceptée, **PowerShell normal** :

```powershell
tailscale up
```

> 🌐 Une page navigateur s'ouvre → connecte-toi avec le compte que tu as créé. Ton PC apparaît maintenant dans le réseau d'Andy.

## 📁 Étape 3 : Préparer le dossier SSH

**PowerShell normal** :

```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\.ssh" -Force
```

## 📤 Étape 4 : Envoyer tes infos à Andy

**PowerShell normal** :

```powershell
# Exécute ces 2 commandes et envoie les résultats à Andy
tailscale ip -4
$env:USERNAME
```

> 📤 Envoie l'IP et le username à Andy. C'est tout ce dont il a besoin.

---

## ⏳ Andy prend le relais

Une fois qu'Andy a tes infos, il se connecte en SSH sur ton PC et installe tout :

- ✅ Git Bash portable
- ✅ Claude Code + claude-code-router (ccr)
- ✅ 14 modèles OpenRouter (7 gratuits + 7 payants)
- ✅ 10 modèles Ollama Cloud via VPS
- ✅ Lanceur `cc` avec menu interactif
- ✅ Correction du bug actuel (cc → Ollama au lieu d'OpenRouter)

---

## 🚀 Utilisation quotidienne (après installation)

Ouvrir **Git Bash** et taper :

```bash
cc
```

| Commande | Modèle | Prix |
|----------|--------|------|
| `cc owl` | owl-alpha | 🆓 Gratuit |
| `cc q3c` | Qwen3 Coder | 🆓 Gratuit |
| `cc dp4` | DeepSeek V4 Pro | 💰 Payant |
| `cc s4` | Claude Sonnet 4 | 💰 Payant |
| `cc d` | DeepSeek V4 Pro (VPS) | ☁️ Gratuit |
| `cc g52` | GLM-5.2 (VPS) | ☁️ Gratuit |

## 🛠️ Dépannage rapide

- **`cc` → commande introuvable** : redémarre la session Windows
- **Erreur 401** : clé OpenRouter à changer dans `C:\Users\%USERNAME%\.claude-code-router\config.json`
- **ccr ne démarre pas** : dans Git Bash → `ccr start`

---
🤖 Généré avec [Claude Code](https://claude.com/claude-code)
