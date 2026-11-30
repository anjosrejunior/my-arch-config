# ####################################################################################
# ///// CLIPBOARD E CAPTURA DE TELA — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "CLIPBOARD").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// CLIPBOARD
# ####################################################################################

log "Clipboard e Captura de Tela"

step "Instalando wl-clipboard, cliphist, grim e slurp..."
sudo pacman -S --needed --noconfirm wl-clipboard cliphist grim slurp

ok "Ferramentas de clipboard instaladas."
