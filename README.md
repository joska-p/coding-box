# coding-box

Environnement de développement reproductible dans un conteneur **Podman** (Debian Bookworm) prêt à l'emploi.

## Ce qui est inclus

- **Système & CLI** : `git`, `gh` (GitHub CLI), `zsh` (Oh My Zsh + Powerlevel10k + `zsh-autosuggestions` + `zsh-syntax-highlighting`), `ripgrep`, `fd`, `bat`, `jq`, `fzf`, `tree`, `unzip`, `ffmpeg`, `imagemagick`, `build-essential`.
- **Langages & runtimes** :
  - **Python** via `uv` (avec Python par défaut installé).
  - **Rust** via `rustup` (`clippy`, `rustfmt`, `rust-analyzer`).
  - **JS / TypeScript** via `Vite+` (`vp`).
- **Agents IA CLI** : `opencode` et Antigravity CLI (`agy`).
- **Dotfiles** : [dotfiles/.zshrc](dotfiles/.zshrc), [dotfiles/.p10k.zsh](dotfiles/.p10k.zsh), [dotfiles/.gitconfig](dotfiles/.gitconfig).

## Prérequis sur le host

- `podman` et `podman compose` (ou `podman-compose`)
- `make` (optionnel, toutes les commandes restent utilisables directement avec `podman compose`)

## Mise en place sur un nouveau host

1. **Cloner le dépôt** (idéalement dans ton dossier de projets, par exemple `~/dev/coding-box`) :

   ```bash
   mkdir -p ~/dev && cd ~/dev
   git clone https://github.com/joska-p/coding-box.git
   cd coding-box
   ```

   > Par défaut, [compose.yaml](compose.yaml) monte le dossier parent (`..`) dans `/workspace`.
   > Si tu clones `coding-box` ailleurs, précise `WORKSPACE_DIR` avant de lancer :
   >
   > ```bash
   > export WORKSPACE_DIR=~/dev
   > ```

2. **Construire et démarrer le conteneur** :

   ```bash
   make up
   ```

   _(Équivalent sans `make` : `USER_UID=$(id -u) USER_GID=$(id -g) podman compose up -d`)_

3. **Entrer dans le shell** :

   ```bash
   make shell
   ```

## Configuration initiale (manuelle dans la box)

Les volumes nommés dans [compose.yaml](compose.yaml) conservent tes identifiants et clés même si tu reconstruis l'image (`make rebuild`). À faire une seule fois par machine :

1. **Créer une nouvelle clé SSH** :

   ```bash
   ssh-keygen -t ed25519 -C "james@gmail.com"
   cat ~/.ssh/id_ed25519.pub
   ```

   Ajoute ensuite la clé publique sur GitHub (`Settings -> SSH and GPG keys`).

2. **Connecter GitHub CLI** :

   ```bash
   gh auth login
   ```

3. **Connecter les agents IA** (si utilisés) :
   - `agy` (Antigravity CLI)
   - `opencode`

## Commandes courantes

| Commande              | Action                                                        |
| :-------------------- | :------------------------------------------------------------ |
| `make help`           | Liste toutes les cibles disponibles                           |
| `VITE_PORT=5174 make up` | Démarre avec un port Vite personnalisé (défaut : 5173)     |
| `make up`             | Construit (si besoin) et démarre le conteneur                 |
| `make shell`          | Ouvre un terminal `zsh` dans `coding-box`                     |
| `make down`           | Stoppe et supprime le conteneur (conserve les volumes d'auth) |
| `make rebuild`        | Reconstruit l'image sans cache et recrée le conteneur         |
| `make apply-dotfiles` | Pousse les dotfiles modifiés dans le conteneur en cours       |
| `make status`         | Vérifie l'état du conteneur                                   |

> Si `coding-box` est monté dans `/workspace/coding-box`, tu peux aussi exécuter `./scripts/apply-dotfiles.sh` depuis l'intérieur du conteneur pour lier symboliquement tes dotfiles.

## Structure du dépôt

```text
coding-box/
├── Dockerfile                # Image complète (paquets, toolchains, CLI IA, Oh My Zsh)
├── compose.yaml              # Config Podman (keep-id, volumes persistants, network host)
├── Makefile                  # Commandes simples côté host
├── dotfiles/                 # Configs shell et git versionnées
│   ├── .zshrc
│   ├── .p10k.zsh
│   └── .gitconfig
└── scripts/
    └── apply-dotfiles.sh     # Lie dotfiles/ vers $HOME dans le conteneur
```
