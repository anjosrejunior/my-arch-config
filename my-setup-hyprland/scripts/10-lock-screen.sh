# ####################################################################################
# ///// LOCK SCREEN E SUSPENSÃO (HYPRLOCK + HYPRIDLE) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "LOCK SCREEN & SUPENSÃO DE SISTEMA").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// LOCK SCREEN & SUPENSÃO DE SISTEMA
# ####################################################################################

log "Lock Screen (Hyprlock + Hypridle)"

step "Instalando hyprlock e hypridle..."
sudo pacman -S --needed --noconfirm hyprlock hypridle

step "Copiando configurações do hypridle e hyprlock..."
mkdir -p "$HOME/.config/hypr"
for arquivo in hypridle.conf hyprlock.conf; do
    if [ -f "$SCRIPT_DIR/hypr/$arquivo" ]; then
        cp "$SCRIPT_DIR/hypr/$arquivo" "$HOME/.config/hypr/$arquivo"
        ok "$arquivo copiado para $HOME/.config/hypr/"
    else
        warn "$arquivo não encontrado em $SCRIPT_DIR/hypr/"
    fi
done

# O hypridle é iniciado pelo hyprland.lua (autostart). Bloqueia após 5 minutos sem uso.
ok "Bloqueio automático após 5 minutos configurado."
