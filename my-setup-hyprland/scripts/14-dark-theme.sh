# ####################################################################################
# ///// TEMA ESCURO (DARK THEME) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "DARK THEME").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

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
