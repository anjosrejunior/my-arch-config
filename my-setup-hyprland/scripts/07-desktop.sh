# ####################################################################################
# ///// ÁREA DE TRABALHO — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "WAYBAR", "ROFI", "DARK THEME" e
# "WALLPAPER").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// WAYBAR
# ####################################################################################

log "Waybar"

step "Instalando Waybar..."
sudo pacman -S --needed --noconfirm waybar

WAYBAR_SRC_DIR="$SCRIPT_DIR/waybar"
WAYBAR_DST_DIR="$HOME/.config/waybar"

step "Criando diretório de destino..."
mkdir -p "$WAYBAR_DST_DIR"

if [ -d "$WAYBAR_SRC_DIR" ]; then
    step "Copiando configurações do Waybar..."

    if [ -f "$WAYBAR_SRC_DIR/config.jsonc" ]; then
        cp "$WAYBAR_SRC_DIR/config.jsonc" "$WAYBAR_DST_DIR/config.jsonc"
        ok "config.jsonc copiado para $WAYBAR_DST_DIR/"
    else
        warn "config.jsonc não encontrado em $WAYBAR_SRC_DIR/"
    fi

    if [ -f "$WAYBAR_SRC_DIR/style.css" ]; then
        cp "$WAYBAR_SRC_DIR/style.css" "$WAYBAR_DST_DIR/style.css"
        ok "style.css copiado para $WAYBAR_DST_DIR/"
    else
        warn "style.css não encontrado em $WAYBAR_SRC_DIR/"
    fi
else
    warn "Diretório $WAYBAR_SRC_DIR/ não encontrado; configurações do Waybar não copiadas."
fi

ok "Waybar configurado."

# ####################################################################################
# ///// ROFI
# ####################################################################################

log "Rofi"

step "Instalando Rofi..."
if ! command -v rofi &>/dev/null; then
    sudo pacman -S --needed --noconfirm rofi
fi

ROFI_SRC_DIR="$SCRIPT_DIR/rofi"
ROFI_DST_DIR="$HOME/.config/rofi"

step "Criando diretórios de destino..."
mkdir -p "$ROFI_DST_DIR"
mkdir -p "$BIN_DST_DIR"

if [ -d "$ROFI_SRC_DIR" ]; then
    step "Copiando configurações do Rofi..."

    if [ -f "$ROFI_SRC_DIR/config.rasi" ]; then
        cp "$ROFI_SRC_DIR/config.rasi" "$ROFI_DST_DIR/config.rasi"
        ok "config.rasi copiado para $ROFI_DST_DIR/"
    else
        warn "config.rasi não encontrado em $ROFI_SRC_DIR/"
    fi

    if [ -f "$ROFI_SRC_DIR/powermenu.rasi" ]; then
        cp "$ROFI_SRC_DIR/powermenu.rasi" "$ROFI_DST_DIR/powermenu.rasi"
        ok "powermenu.rasi copiado para $ROFI_DST_DIR/"
    else
        warn "powermenu.rasi não encontrado em $ROFI_SRC_DIR/"
    fi

    if [ -f "$ROFI_SRC_DIR/rofi-powermenu.sh" ]; then
        # Preserva a extensão .sh no código-fonte para que editores (ex: Zed) identifiquem a sintaxe e o ícone do Shell Script.
        # No destino ($BIN_DST_DIR), a extensão é removida para seguir a convenção POSIX/Linux de comandos binários
        # e simplificar a chamada no Systemd e no terminal (ex: rodar apenas 'rofi-powermenu' em vez de 'rofi-powermenu.sh').
        cp "$ROFI_SRC_DIR/rofi-powermenu.sh" "$BIN_DST_DIR/rofi-powermenu"
        chmod +x "$BIN_DST_DIR/rofi-powermenu"
        ok "rofi-powermenu.sh copiado e tornado executável em $BIN_DST_DIR/rofi-powermenu"
    else
        warn "rofi-powermenu.sh não encontrado em $ROFI_SRC_DIR/"
    fi

    # Menu de VPN WireGuard (mesma convenção de nome do powermenu: sem .sh no destino)
    if [ -f "$ROFI_SRC_DIR/vpn-menu.sh" ]; then
        cp "$ROFI_SRC_DIR/vpn-menu.sh" "$BIN_DST_DIR/vpn-menu"
        chmod +x "$BIN_DST_DIR/vpn-menu"
        ok "vpn-menu.sh copiado e tornado executável em $BIN_DST_DIR/vpn-menu"
    else
        warn "vpn-menu.sh não encontrado em $ROFI_SRC_DIR/"
    fi
else
    warn "Diretório $ROFI_SRC_DIR/ não encontrado; configurações do Rofi não copiadas."
fi

ok "Rofi configurado."

# ####################################################################################
# ///// NOTIFICAÇÕES (DUNST)
# ####################################################################################
# O daemon é iniciado pelo hyprland.lua (autostart). O libnotify fornece o notify-send,
# usado pela captura de tela e pelo menu de VPN.

log "Notificações (Dunst)"

step "Instalando dunst e libnotify..."
sudo pacman -S --needed --noconfirm dunst libnotify

ok "Dunst configurado."

# ####################################################################################
# ///// TERMINAL PADRÃO DO SISTEMA (KITTY)
# ####################################################################################
# Apps que abrem um terminal sozinhos (ex.: micro ao abrir .txt pelo gerenciador de
# arquivos, via GIO) usam o xdg-terminal-exec. A variável $terminal do hyprland.lua
# vale só para os atalhos do compositor, por isso não basta para isso.
# O kitty já foi instalado no 06-display.sh.

log "Terminal padrão (xdg-terminal-exec + kitty)"

step "Instalando xdg-terminal-exec..."
sudo pacman -S --needed --noconfirm xdg-terminal-exec

step "Definindo o kitty como terminal padrão..."
mkdir -p "$HOME/.config"
printf '%s\n' kitty.desktop > "$HOME/.config/xdg-terminals.list"
ok "kitty definido em $HOME/.config/xdg-terminals.list"

# Fallback: algumas versões do GLib procuram o programa x-terminal-emulator.
step "Criando fallback x-terminal-emulator..."
if sudo ln -sf /usr/bin/kitty /usr/local/bin/x-terminal-emulator; then
    ok "x-terminal-emulator apontando para kitty."
else
    warn "Não foi possível criar /usr/local/bin/x-terminal-emulator."
fi

ok "Terminal padrão configurado."

# ####################################################################################
# ///// DARK THEME
# ####################################################################################

log "Tema Escuro (Dark Theme)"

step "Instalando pacotes de tema..."
sudo pacman -S --needed --noconfirm materia-gtk-theme qt5ct qt6ct kvantum papirus-icon-theme breeze-cursors

# A aplicação do tema via gsettings fica no post-install.sh: exige a sessão D-Bus gráfica.

if [ ! -d /usr/share/icons/breeze_cursors ]; then
    warn "Diretório /usr/share/icons/breeze_cursors não encontrado. Confira o nome real do tema com: ls /usr/share/icons | grep -i breeze (e ajuste XCURSOR_THEME no hyprland.lua)."
fi

ok "Pacotes de tema instalados (o tema é aplicado no post-install.sh)."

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