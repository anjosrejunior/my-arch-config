# ####################################################################################
# ///// TERMINAL PADRÃO (KITTY) — INSTALL ARCH LINUX
# ####################################################################################
# Define o kitty como terminal padrão do sistema (xdg-terminal-exec + fallback).
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// TERMINAL PADRÃO DO SISTEMA (KITTY)
# ####################################################################################
# Apps que abrem um terminal sozinhos (ex.: micro ao abrir .txt pelo gerenciador de
# arquivos, via GIO) usam o xdg-terminal-exec. A variável $terminal do hyprland.lua
# vale só para os atalhos do compositor, por isso não basta para isso.
# O kitty já foi instalado no 07-hyprland-session.sh.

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
