#!/usr/bin/env bash
# ####################################################################################
# ///// POST INSTALL ARCH LINUX
# ####################################################################################
# Pós-instalação: ativa no Systemd os serviços de usuário que dependem de uma
# sessão gráfica ativa (PipeWire, OBS Loopback, Obsidian Sync e agente de polkit),
# aplica o tema escuro (gsettings), configura o rclone (remoto mydrive), cria a
# chave SSH do GitHub e a carrega no ssh-agent (passphrase pedida uma vez por boot).
# A VPN WireGuard não é configurada aqui: use o vpn-setup.sh, quando tiver o .conf.
# Execute APÓS o primeiro login gráfico (os comandos usam systemctl --user).
# Os comandos de instalação dos pacotes continuam no install.sh; aqui ficam
# apenas a cópia das configs (.service), a ativação dos serviços e as etapas
# que pedem interação do usuário (senha da chave SSH, login OAuth do Drive).
#
# Variáveis opcionais:
#   RCLONE_CONF_SRC=/caminho/rclone.conf  # copia uma config do rclone já pronta (com tokens)
# ####################################################################################

set -Eeuo pipefail

# ---- Carrega a biblioteca comum (funções, checklist, SCRIPT_DIR, BIN_DST_DIR) ----
MY_SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$MY_SETUP_DIR/scripts/lib/common.sh"

SYSTEMD_USER_DIR="$HOME/.config/systemd/user"

# ####################################################################################
# ///// PIPE WIRE
# ####################################################################################

log "Áudio (PipeWire)"

step "Ativando serviços do PipeWire..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber || warn "Não foi possível ativar pipewire pipewire-pulse wireplumber"

ok "Serviços de áudio ativados."

# ####################################################################################
# ///// OBS STUDIO & LOOPBACK
# ####################################################################################

log "OBS Studio e v4l2loopback"

step "Criando diretório systemd de usuário..."
mkdir -p "$SYSTEMD_USER_DIR"

step "Copiando serviço systemd do OBS Loopback..."
if [ -f "$SCRIPT_DIR/obs/obs-v4l2loopback.service" ]; then
    cp "$SCRIPT_DIR/obs/obs-v4l2loopback.service" "$SYSTEMD_USER_DIR/obs-v4l2loopback.service"
    ok "obs-v4l2loopback.service copiado para ~/.config/systemd/user/"
else
    warn "obs-v4l2loopback.service não encontrado em $SCRIPT_DIR/obs/"
fi

step "Ativando serviço no Systemd..."
systemctl --user daemon-reload || warn "systemctl daemon-reload falhou."
systemctl --user enable --now obs-v4l2loopback.service || warn "Não foi possível ativar obs-v4l2loopback.service."

ok "OBS Loopback ativado."

# ####################################################################################
# ///// OBSIDIAN SYNC
# ####################################################################################

log "Obsidian Sync"

step "Criando diretório systemd de usuário..."
mkdir -p "$SYSTEMD_USER_DIR"

step "Copiando serviço systemd do Obsidian Sync..."
if [ -f "$SCRIPT_DIR/obsidian-rclone/obsidian-sync.service" ]; then
    cp "$SCRIPT_DIR/obsidian-rclone/obsidian-sync.service" "$SYSTEMD_USER_DIR/obsidian-sync.service"
    ok "obsidian-sync.service copiado para ~/.config/systemd/user/"
else
    warn "obsidian-sync.service não encontrado em $SCRIPT_DIR/obsidian-rclone/"
fi

step "Ativando serviço no Systemd..."
systemctl --user daemon-reload || warn "systemctl daemon-reload falhou."
systemctl --user enable --now obsidian-sync.service || warn "Não foi possível ativar obsidian-sync.service."

ok "Obsidian Sync ativado."

# ####################################################################################
# ///// AGENTE DE POLKIT (HYPRPOLKITAGENT)
# ####################################################################################

log "Agente de Polkit (hyprpolkitagent)"

step "Ativando serviço no Systemd..."
systemctl --user enable --now hyprpolkitagent.service || warn "Não foi possível ativar hyprpolkitagent.service."

ok "hyprpolkitagent ativado."

# ####################################################################################
# ///// TEMA ESCURO (GSETTINGS)
# ####################################################################################
# Precisa da sessão D-Bus gráfica, por isso fica aqui e não no install.sh.

log "Tema escuro (gsettings)"

if command -v gsettings &>/dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Materia-dark' || warn "Falha ao definir gtk-theme."
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || warn "Falha ao definir color-scheme."
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' || warn "Falha ao definir icon-theme."
    gsettings set org.gnome.desktop.interface cursor-theme 'breeze_cursors' || warn "Falha ao definir cursor-theme."
    ok "Tema escuro aplicado."
else
    warn "gsettings não encontrado; tema não aplicado."
fi

# ####################################################################################
# ///// RCLONE (REMOTO MYDRIVE)
# ####################################################################################
# O obsidian-sync usa o remoto 'mydrive'. Sem ele o sync fica desativado.

log "Rclone (remoto mydrive)"

RCLONE_CONF_DST="$HOME/.config/rclone/rclone.conf"

if rclone listremotes 2>/dev/null | grep -q "^mydrive:"; then
    ok "Remoto 'mydrive' já configurado."
elif [ -n "${RCLONE_CONF_SRC:-}" ] && [ -f "$RCLONE_CONF_SRC" ]; then
    step "Copiando configuração do rclone de $RCLONE_CONF_SRC..."
    mkdir -p "$(dirname "$RCLONE_CONF_DST")"
    cp "$RCLONE_CONF_SRC" "$RCLONE_CONF_DST"
    chmod 600 "$RCLONE_CONF_DST"
    if rclone listremotes 2>/dev/null | grep -q "^mydrive:"; then
        ok "Remoto 'mydrive' restaurado a partir do arquivo informado."
    else
        warn "O arquivo informado não contém o remoto 'mydrive'."
    fi
else
    # Sem arquivo pronto: abre o login OAuth do Google Drive no navegador.
    # Assume que o remoto 'mydrive' é do tipo 'drive' (Google Drive), como o sync-obsidian espera.
    step "Remoto 'mydrive' não encontrado. Iniciando o login do Google Drive (abre o navegador)..."
    if rclone config create mydrive drive scope=drive; then
        ok "Remoto 'mydrive' criado."
    else
        warn "Não foi possível criar o remoto 'mydrive'. Rode manualmente: rclone config"
    fi
fi

# ####################################################################################
# ///// CHAVE SSH DO GITHUB
# ####################################################################################

log "Chave SSH para o GitHub"

if ! command -v ssh-keygen &> /dev/null; then
    step "Instalando OpenSSH..."
    sudo pacman -S --needed --noconfirm openssh
fi

SSH_DIR="$HOME/.ssh"
SSH_KEY="$SSH_DIR/github_key"
SSH_CONFIG="$SSH_DIR/config"
PUBLIC_KEY_TXT="$HOME/chave_publica_github.txt"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# Agente SSH: mantém a chave destravada na memória, então a passphrase é pedida uma só vez
# por boot. O ~/.ssh/config já tem "AddKeysToAgent yes" e o .zshrc aponta SSH_AUTH_SOCK
# para este mesmo socket. Precisa de sessão de usuário, por isso fica aqui.
step "Ativando o agente SSH (ssh-agent)..."
systemctl --user enable --now ssh-agent.service || warn "Não foi possível ativar ssh-agent.service."
export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/ssh-agent.socket"

if [ -f "$SSH_KEY" ]; then
    ok "Chave SSH já existe em $SSH_KEY. Geração pulada."

    # Chave existente: carrega no agente só se ainda não estiver lá (pede a passphrase uma vez).
    if ssh-add -l 2>/dev/null | grep -qF "$(ssh-keygen -lf "${SSH_KEY}.pub" | awk '{print $2}')"; then
        ok "Chave já carregada no ssh-agent."
    else
        step "Carregando a chave no ssh-agent (vai pedir a passphrase uma vez)..."
        ssh-add "$SSH_KEY" || warn "Não foi possível carregar a chave no ssh-agent."
    fi
else
    # Comentário da chave: e-mail do Git (o install.sh não é executado aqui, então lê do git config).
    KEY_COMMENT="$(git config --global user.email || true)"
    while [ -z "$KEY_COMMENT" ]; do
        read -rp "Digite o e-mail da sua conta do GitHub (usado como comentário da chave): " KEY_COMMENT
    done

    SSH_PASSPHRASE=""
    while [ -z "$SSH_PASSPHRASE" ]; do
        read -rsp "Digite uma senha (passphrase) para a chave SSH do GitHub: " SSH_PASSPHRASE
        echo ""
        [ -z "$SSH_PASSPHRASE" ] && warn "A senha não pode ficar em branco."
    done

    ssh-keygen -t ed25519 -C "$KEY_COMMENT" -f "$SSH_KEY" -N "$SSH_PASSPHRASE" > /dev/null

    # Carrega a chave no agente reaproveitando a passphrase digitada acima (sem pedir de novo).
    # O SSH_ASKPASS entrega a passphrase via variável de ambiente; o arquivo temporário é removido logo em seguida.
    ASKPASS_TMP="$(mktemp)"
    cat > "$ASKPASS_TMP" << 'EOF'
#!/usr/bin/env bash
printf '%s\n' "$SSH_PASSPHRASE"
EOF
    chmod 700 "$ASKPASS_TMP"
    if SSH_PASSPHRASE="$SSH_PASSPHRASE" SSH_ASKPASS="$ASKPASS_TMP" SSH_ASKPASS_REQUIRE=force \
        ssh-add "$SSH_KEY" < /dev/null; then
        ok "Chave carregada no ssh-agent; a passphrase não será pedida de novo nesta sessão."
    else
        warn "Não foi possível carregar a chave no ssh-agent; ela será pedida no primeiro uso."
    fi
    rm -f "$ASKPASS_TMP"
    unset SSH_PASSPHRASE
    chmod 600 "$SSH_KEY"
    chmod 644 "${SSH_KEY}.pub"

    if ! grep -q "Host github.com" "$SSH_CONFIG" 2>/dev/null; then
        cat << EOF >> "$SSH_CONFIG"

# Configuração da chave SSH para o GitHub
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/github_key
    IdentitiesOnly yes
    AddKeysToAgent yes
EOF
        chmod 600 "$SSH_CONFIG"
        ok "Arquivo ~/.ssh/config atualizado com as regras do GitHub."
    fi

    cp "${SSH_KEY}.pub" "$PUBLIC_KEY_TXT"
    chmod 644 "$PUBLIC_KEY_TXT"

    ok "Chave SSH gerada com sucesso!"
    ok "Chave privada: $SSH_KEY"
    ok "Cópia da chave pública pronta em: $PUBLIC_KEY_TXT"
    warn "Cadastre a chave PÚBLICA em https://github.com/settings/keys"
fi

echo ""
warn "Sua chave PÚBLICA do GitHub está abaixo e em '$PUBLIC_KEY_TXT':"
echo "--------------------------------------------------------------------------------"
cat "${SSH_KEY}.pub"
echo "--------------------------------------------------------------------------------"

# ####################################################################################
# ///// FIM
# ####################################################################################

log "Pós-instalação concluída!"

finish_checklist
ok "Checklist salvo em: $CHECKLIST_FILE"

REBOOT=""
while true; do
    read -rp "Reiniciar agora para aplicar as mudanças? [s/N]: " REBOOT
    case "${REBOOT:-}" in
        [sS]|[sS][iI][mM]|[yY]|[yY][eE][sS])
            ok "Reiniciando o sistema..."
            sudo shutdown -r now
            break
            ;;
        [nN]|[nN][ãaÃoO]|"")
            ok "Reinicialização adiada. Faça logout/login para aplicar as mudanças de sessão (zsh, docker, systemd --user)."
            break
            ;;
        *)
            warn "Resposta inválida. Use 's' (sim) ou 'n' (não)."
            ;;
    esac
done