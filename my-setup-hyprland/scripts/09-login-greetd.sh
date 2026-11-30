# ####################################################################################
# ///// GERENCIADOR DE LOGIN (GREETD + TUIGREET) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "GERENCIADOR DE LOGIN — GREETD + TUIGREET").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// GERENCIADOR DE LOGIN — GREETD + TUIGREET
# ####################################################################################

GREETD_SRC_DIR="$SCRIPT_DIR/greetd"

log "Gerenciador de Login (GreetD + Tuigreet)"

step "Instalando greetd e tuigreet..."
sudo pacman -S --needed --noconfirm greetd greetd-tuigreet

if [ -d "$GREETD_SRC_DIR" ]; then

    step "Copiando configuração do greetd..."
    if [ -f "$GREETD_SRC_DIR/config.toml" ]; then
        sudo mkdir -p /etc/greetd
        sudo cp "$GREETD_SRC_DIR/config.toml" /etc/greetd/config.toml
        sudo chmod 644 /etc/greetd/config.toml
        ok "config.toml copiado para /etc/greetd/"
    else
        warn "config.toml não encontrado em $GREETD_SRC_DIR/"
    fi

    step "Backup do PAM e configuração para auto-unlock do GNOME Keyring..."
    PAM_FILE="/etc/pam.d/greetd"

    if [ -f "$GREETD_SRC_DIR/greetd" ]; then
        if [ -f "$PAM_FILE" ]; then
            PAM_BACKUP="${PAM_FILE}.bak.$(date +%s)"
            sudo cp "$PAM_FILE" "$PAM_BACKUP"
            ok "Backup do PAM criado em: $PAM_BACKUP"
        fi

        sudo cp "$GREETD_SRC_DIR/greetd" "$PAM_FILE"
        sudo chmod 644 "$PAM_FILE"
        ok "Arquivo PAM greetd copiado para $PAM_FILE"
    else
        warn "Arquivo PAM $GREETD_SRC_DIR/greetd não encontrado/"
    fi

else
    warn "Diretório $GREETD_SRC_DIR/ não encontrado; configurações do greetd não copiadas."
fi

step "Definindo permissões do greeter e criando cache..."
sudo usermod -aG video,input greeter
sudo mkdir -p /var/cache/tuigreet
sudo chown -R greeter:greeter /var/cache/tuigreet

step "Habilitando serviço greetd..."
sudo systemctl enable greetd

ok "GreetD + Tuigreet configurados com sucesso."
