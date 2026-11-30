# ####################################################################################
# ///// SESSÃO HYPRLAND (HYPRLAND, POLKIT, UWSM) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "HYPRLAND", "UWSM" e "AGENTE DE POLKIT").
# Instala o Hyprland, os headers do kernel e o gerenciador de sessão.
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// HYPRLAND
# ####################################################################################

log "Hyprland"

step "Instalando Hyprland e dependências..."
sudo pacman -S --needed --noconfirm \
    hyprland \
    kitty \
    mesa \
    lib32-mesa \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk \
    xdg-utils

ok "Hyprland e dependências instalados."

# ####################################################################################
# ///// HEADERS DO KERNEL
# ####################################################################################
# Necessários para compilar módulos DKMS (NVIDIA e v4l2loopback). Instala os headers
# apenas dos kernels presentes na máquina (mesma lógica do setup KDE).

log "Headers do kernel"

step "Instalando headers dos kernels instalados..."
HEADERS_PKGS=()
for kernel in linux linux-lts linux-zen linux-hardened; do
    if pacman -Q "$kernel" &>/dev/null; then
        HEADERS_PKGS+=("${kernel}-headers")
    fi
done

if [ "${#HEADERS_PKGS[@]}" -eq 0 ]; then
    warn "Nenhum kernel conhecido (linux, linux-lts, linux-zen, linux-hardened) encontrado; headers não instalados."
else
    sudo pacman -S --needed --noconfirm "${HEADERS_PKGS[@]}"
    ok "Headers instalados: ${HEADERS_PKGS[*]}"
fi

# ####################################################################################
# ///// AGENTE DE POLKIT (HYPRPOLKITAGENT)
# ####################################################################################
# Pedidos de senha de administrador (pkexec, GParted, etc.) precisam de um agente.
# O serviço de usuário é habilitado no post-install.sh (exige sessão gráfica).

log "Agente de Polkit (hyprpolkitagent)"

step "Instalando hyprpolkitagent..."
sudo pacman -S --needed --noconfirm hyprpolkitagent

ok "hyprpolkitagent instalado."

step "Criando diretório de config do hyprland..."
mkdir -p "$HOME/.config/hypr"

step "Copiando hyprland.lua..."

if [ "${NVIDIA_CHOICE}" = "1050ti" ]; then
    HYPRLAND_SRC_NAME="hyprland-1050ti.lua"
else
    HYPRLAND_SRC_NAME="hyprland.lua"
fi

HYPRLAND_SRC="$SCRIPT_DIR/hypr/$HYPRLAND_SRC_NAME"
HYPRLAND_DST="$HOME/.config/hypr/hyprland.lua"

if [ -f "$HYPRLAND_SRC" ]; then
    mkdir -p "$HOME/.config/hypr"
    cp "$HYPRLAND_SRC" "$HYPRLAND_DST"
    ok "$HYPRLAND_SRC_NAME copiado para $HYPRLAND_DST"
else
    warn "Arquivo de origem não encontrado em $HYPRLAND_SRC"
fi

# ####################################################################################
# ///// UWSM
# ####################################################################################

log "UWSM (Universal Wayland Session Manager)"

step "Instalando UWSM..."
sudo pacman -S --needed --noconfirm uwsm
