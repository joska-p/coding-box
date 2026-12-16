USER_UID        := $(shell id -u)
USER_GID        := $(shell id -g)
RENDER_GID      := $(shell stat -c '%g' /dev/dri/renderD128 2>/dev/null)
WAYLAND_SOCKET  := $(XDG_RUNTIME_DIR)/$(WAYLAND_DISPLAY)
COMPOSE         := USER_UID=$(USER_UID) USER_GID=$(USER_GID) RENDER_GID=$(RENDER_GID) WAYLAND_SOCKET=$(WAYLAND_SOCKET) WAYLAND_DISPLAY=$(WAYLAND_DISPLAY) DISPLAY=$(DISPLAY) podman compose


.PHONY: help build rebuild up down restart shell logs status apply-dotfiles

help: ## Affiche les commandes disponibles
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

build: ## Construit l'image Podman
	$(COMPOSE) build

rebuild: ## Reconstruit l'image sans cache et redémarre le conteneur
	$(COMPOSE) build --no-cache
	$(COMPOSE) up -d --force-recreate

up: ## Démarre la coding-box en arrière-plan (build si nécessaire)
	$(COMPOSE) up -d

down: ## Arrête et supprime le conteneur (conserve les volumes d'auth)
	$(COMPOSE) down

restart: ## Redémarre le conteneur
	$(COMPOSE) restart

shell: ## Ouvre un shell zsh dans la coding-box
	podman exec -it coding-box zsh

logs: ## Affiche les logs du conteneur
	$(COMPOSE) logs -f

status: ## Affiche l'état du conteneur
	podman ps -a --filter name=coding-box

apply-dotfiles: ## Copie les dotfiles du repo dans le conteneur actif
	podman cp dotfiles/. coding-box:/home/dev/
	podman exec -u 0 coding-box chown $(USER_UID):$(USER_GID) /home/dev/.zshrc /home/dev/.p10k.zsh /home/dev/.gitconfig
