# ####################################################################################
# ///// ÁUDIO (PIPEWIRE) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "AUDIO (PIPEWIRE)").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// AUDIO (PIPEWIRE)
# ####################################################################################

log "Áudio (PipeWire)"

# jack2 conflita com pipewire-jack e ambos fornecem "jack". Não removemos o jack2 com
# "pacman -R" antes: ele falha se qualquer pacote depender do jack2 (foi o erro do
# checklist). Em vez disso, o próprio pacman troca o pacote na instalação: pipewire-jack
# já satisfaz as dependências "jack", e --ask 4 aceita automaticamente o conflito.
if pacman -Qq jack2 &>/dev/null; then
    step "jack2 instalado: será substituído por pipewire-jack (conflito)."
fi

step "Instalando PipeWire e ferramentas..."
if ! sudo pacman -S --needed --noconfirm --ask 4 \
    pipewire \
    pipewire-alsa \
    pipewire-pulse \
    pipewire-jack \
    wireplumber \
    pavucontrol; then
    err "Falha ao instalar o PipeWire. Se o jack2 ainda estiver instalado, veja quem depende dele com 'pacman -Qi jack2' (campo 'Required By'), remova ou troque esse pacote e rode o install.sh novamente."
    exit 1
fi

step "Instalando controle de brilho e de mídia (teclas do Hyprland)..."
sudo pacman -S --needed --noconfirm brightnessctl playerctl

ok "Áudio, brilho e controle de mídia configurados."

# A ativação dos serviços de usuário do PipeWire (systemctl --user) é feita no
# post-install.sh, pois depende de uma sessão gráfica ativa.
