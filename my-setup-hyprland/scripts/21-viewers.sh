# ####################################################################################
# ///// VISUALIZADORES (MPV, FEH, FFMPEG) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "VISUALIZADORES").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// VISUALIZADORES
# ####################################################################################

log "Visualizadores (Mpv, Feh, FFmpeg)"

step "Instalando mpv, ffmpeg e feh..."
sudo pacman -S --needed --noconfirm mpv ffmpeg feh

ok "Visualizadores instalados."
