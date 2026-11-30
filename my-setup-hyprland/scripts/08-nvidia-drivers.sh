# ####################################################################################
# ///// DRIVERS NVIDIA — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "NVIDIA DRIVERS").
# Só instala algo quando NVIDIA_CHOICE=1050ti (definido em 00-user-input.sh).
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// NVIDIA DRIVERS
# ####################################################################################

if [ "${NVIDIA_CHOICE}" = "1050ti" ]; then
    log "Instalando drivers e suporte NVIDIA..."

    echo "Instalando pacotes de suporte (libva, egl-wayland)..."
    sudo pacman -S --needed --noconfirm libva-nvidia-driver egl-wayland

    echo "Instalando drivers NVIDIA 580xx via YAY..."
    yay -S --noconfirm nvidia-580xx-dkms nvidia-580xx-utils lib32-nvidia-580xx-utils

    ok "Drivers NVIDIA instalados com sucesso."
else
    ok "Opção 'Sem NVIDIA' selecionada. Pulando a instalação de drivers."
fi
