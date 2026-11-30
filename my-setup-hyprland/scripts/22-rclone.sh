# ####################################################################################
# ///// RCLONE — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "RCLONE").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// RCLONE
# ####################################################################################

log "Rclone"

step "Instalando rclone..."
sudo pacman -S --needed --noconfirm rclone

ok "Rclone instalado."
