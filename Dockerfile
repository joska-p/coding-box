FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# 1. Paquets système + GitHub CLI (gh)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    git \
    sudo \
    zsh \
    less \
    procps \
    build-essential \
    pkg-config \
    openssh-client \
    ripgrep \
    fd-find \
    jq \
    fzf \
    bat \
    tree \
    unzip \
    ffmpeg \
    imagemagick \
    glslang-tools \
    shellcheck \
    libgl1-mesa-dri \
    libegl1-mesa \
    mesa-utils \
    && mkdir -p -m 755 /etc/apt/keyrings \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
       -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
       > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && ln -sf /usr/bin/batcat /usr/local/bin/bat \
    && rm -rf /var/lib/apt/lists/*

# 2. Utilisateur non-root (aligné avec l'UID/GID du host pour Podman keep-id)
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid "${USER_GID}" "${USERNAME}" \
    && useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /bin/zsh "${USERNAME}" \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}" \
    && chmod 0440 "/etc/sudoers.d/${USERNAME}"

USER ${USERNAME}
WORKDIR /workspace

ENV HOME="/home/${USERNAME}" \
    PATH="/home/${USERNAME}/.local/bin:/home/${USERNAME}/.cargo/bin:/home/${USERNAME}/.opencode/bin:${PATH}"

# 3. Répertoires persistants (pour conserver les bons droits au montage des volumes Podman)
RUN mkdir -p \
    "${HOME}/.ssh" \
    "${HOME}/.config/gh" \
    "${HOME}/.agents" \
    "${HOME}/.config/opencode" \
    "${HOME}/.local/share/opencode" \
    "${HOME}/.pi" \
    "${HOME}/.omp" \
    "${HOME}/.mitmproxy" \
    "${HOME}/.local/state/zsh" \
    "${HOME}/.gemini" \
    && chmod 700 "${HOME}/.ssh"

# 4. Python (uv)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && uv python install --default

# 5. Rust (rustup)
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path \
    && rustup component add clippy rustfmt rust-analyzer

# 6. Node / TypeScript / Vite+
RUN curl -fsSL https://vite.plus | bash

# 7. Agents IA CLI (OpenCode + Antigravity CLI)
RUN curl -fsSL https://opencode.ai/v2/install | bash \
    && curl -fsSL https://antigravity.google/cli/install.sh | bash

# 8. Shell (Oh My Zsh + Powerlevel10k + plugins)
RUN RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    && ZSH_CUSTOM="${HOME}/.oh-my-zsh/custom" \
    && git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "${ZSH_CUSTOM}/themes/powerlevel10k" \
    && git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM}/plugins/zsh-autosuggestions" \
    && git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting"

# 9. Dotfiles par défaut
COPY --chown=${USER_UID}:${USER_GID} dotfiles/.zshrc "${HOME}/.zshrc"
COPY --chown=${USER_UID}:${USER_GID} dotfiles/.p10k.zsh "${HOME}/.p10k.zsh"
COPY --chown=${USER_UID}:${USER_GID} dotfiles/.gitconfig "${HOME}/.gitconfig"

CMD ["sleep", "infinity"]
