# Claude Code + OpenRouter — Setup Windows pour Liam

## 🤖 Besoin d'aide en direct ? Ouvre le chatbot !

**[👉 OUVRE LE CHATBOT ICI 👈](https://andypaypow.github.io/claude-code-setup/chatbot.html)**

Tu peux lui parler en français, lui envoyer des captures d'écran (clic sur 📎 ou Ctrl+V), et il te guidera pas à pas. Il sait exactement quoi faire à chaque étape.

---

## 🎯 Objectif

---

## 📡 Étape 1 : Installer le serveur SSH

C'est ce qui permet à Andy de se connecter à ton PC à distance.

### 1.1 Ouvrir PowerShell en administrateur

1. Appuie sur **Win+R** (la touche Windows + R en même temps)
2. Tape `powershell`
3. Appuie sur **Ctrl+Shift+Entrée** (les 3 touches en même temps)
4. Une fenêtre bleue s'ouvre. Le titre doit contenir **Administrateur**

### 1.2 Copier et coller les commandes

Copie le bloc entier ci-dessous (Ctrl+C), puis colle-le dans la fenêtre PowerShell admin (Ctrl+V) et appuie sur Entrée :

```powershell
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0; Start-Service sshd; Set-Service -Name sshd -StartupType 'Automatic'; New-NetFirewallRule -Name "OpenSSH-Server" -DisplayName "OpenSSH Server" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22; Get-Service sshd | Format-List Name, Status
```

> 💡 **Tout tient en une seule ligne.** Colle-la, appuie sur Entrée, et laisse tourner (~30 secondes).

### 1.3 Vérifier

À la fin, tu dois voir :
```
Name   : sshd
Status : Running
```

- ✅ Si tu vois **Running** → parfait, passe à l'étape 2.
- ❌ Si tu vois autre chose → envoie un screenshot du message d'erreur à Andy.

**Ferme la fenêtre admin PowerShell.**

---

## 🔗 Étape 2 : Rejoindre le réseau Tailscale d'Andy

> ⚠️ **Andy doit d'abord t'inviter.** Dis à Andy d'aller sur https://login.tailscale.com/admin → cliquer **Invite external user** → entrer ton email. Tu vas recevoir un email avec un lien, clique dessus et accepte.

### 2.1 Ouvrir PowerShell normal

1. **Win+R** → tape `powershell` → Entrée
2. Fenêtre bleue normale (pas admin cette fois)

### 2.2 Se connecter au réseau d'Andy

Copie et colle cette commande, puis Entrée :

```powershell
tailscale up
```

> 🌐 Un navigateur s'ouvre → connecte-toi avec le compte que tu as créé sur Tailscale.

**Vérifie que ça a marché** en tapant :

```powershell
tailscale status
```

Tu dois voir ton PC dans la liste. Si tu vois aussi des machines appartenant à Andy, c'est bon.

---

## 📁 Étape 3 : Créer le dossier `.ssh`

Toujours dans la **même fenêtre PowerShell normale**, copie et colle :

```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\.ssh" -Force
```

Tu dois voir le message qui confirme la création du dossier. Rien de plus à faire ici.

---

## 📤 Étape 4 : Envoyer tes infos à Andy

Toujours dans la **même fenêtre PowerShell**, exécute ces **2 commandes une par une** :

```powershell
tailscale ip -4
```

> 🔢 Ça affiche 4 nombres séparés par des points, exemple : `100.87.65.43`. **Copie ce résultat.**

```powershell
$env:USERNAME
```

> 👤 Ça affiche ton nom d'utilisateur Windows, exemple : `LENOVO`. **Copie ce résultat.**

### Envoie ces 2 infos à Andy (WhatsApp/Signal/Telegram) :

```
IP Tailscale : 100.X.X.X
Username     : TON_USERNAME
```

---

## ⏳ C'est fini pour toi !

Andy va maintenant se connecter à ton PC depuis son VPS et tout installer automatiquement :

- ✅ Git Bash portable
- ✅ Claude Code + claude-code-router (ccr)
- ✅ 14 modèles OpenRouter (7 gratuits + 7 payants)
- ✅ 10 modèles Ollama Cloud via le VPS
- ✅ Lanceur `cc` avec menu interactif
- ✅ Correction du bug (cc → Ollama au lieu d'OpenRouter)

**Ne ferme pas ta session Windows**, laisse ton PC allumé et connecté à Internet le temps qu'Andy travaille dessus. Il te dira quand c'est bon.

---

## 🚀 Utilisation quotidienne (après installation par Andy)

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

## 🛠️ Dépannage

- **PowerShell refuse les scripts** → tape `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` puis réessaie
- **`tailscale up` ne trouve rien** → vérifie que tu as bien accepté l'invitation par email d'Andy
- **`Get-Service sshd` ne montre pas Running** → envoie un screenshot de l'erreur à Andy

---
🤖 Généré avec [Claude Code](https://claude.com/claude-code)
