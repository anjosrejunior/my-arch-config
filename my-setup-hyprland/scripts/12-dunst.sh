# ####################################################################################
# ///// NOTIFICAÇÕES (DUNST) — INSTALL ARCH LINUX
# ####################################################################################
# O daemon é iniciado pelo hyprland.lua (autostart). O libnotify fornece o notify-send,
# usado pela captura de tela e pelo menu de VPN.
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

log "Notificações (Dunst)"

step "Instalando dunst e libnotify..."
sudo pacman -S --needed --noconfirm dunst libnotify

step "Copiando configuração do dunst..."
DUNST_SRC="$SCRIPT_DIR/dunst/dunstrc"
DUNST_DST_DIR="$HOME/.config/dunst"
mkdir -p "$DUNST_DST_DIR"
if [ -f "$DUNST_SRC" ]; then
    cp "$DUNST_SRC" "$DUNST_DST_DIR/dunstrc"
    ok "dunstrc copiado para $DUNST_DST_DIR/"
else
    warn "dunstrc não encontrado em $DUNST_SRC"
fi

ok "Dunst configurado."
