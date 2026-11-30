# ####################################################################################
# ///// WALLPAPER (HYPRPAPER) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "WALLPAPER").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// WALLPAPER
# ####################################################################################

log "Wallpaper (Hyprpaper)"

step "Instalando hyprpaper..."
sudo pacman -S --needed --noconfirm hyprpaper

step "Criando diretórios..."
mkdir -p "$HOME/wallpapers"
mkdir -p "$HOME/.config/hypr"

if [ -f "$SCRIPT_DIR/wallpaper.jpg" ]; then
    cp "$SCRIPT_DIR/wallpaper.jpg" "$HOME/wallpapers/wallpaper.jpg"
    ok "wallpaper.jpg copiado para $HOME/wallpapers/"
else
    warn "wallpaper.jpg não encontrado em $SCRIPT_DIR/"
fi

step "Copiando configuração do hyprpaper..."
HYPRPAPER_SRC="$SCRIPT_DIR/hypr/hyprpaper.conf"
HYPRPAPER_DST="$HOME/.config/hypr/hyprpaper.conf"
if [ -f "$HYPRPAPER_SRC" ]; then
    cp "$HYPRPAPER_SRC" "$HYPRPAPER_DST"
    ok "hyprpaper.conf copiado para $HYPRPAPER_DST"
else
    warn "hyprpaper.conf não encontrado em $HYPRPAPER_SRC"
fi

ok "Wallpaper configurado."
