# ####################################################################################
# ///// THUNAR E FERRAMENTAS DE ARQUIVOS — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "THUNAR E FERRAMENTAS DE ARQUIVOS").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// THUNAR E FERRAMENTAS DE ARQUIVOS
# ####################################################################################

log "Thunar e Ferramentas de Arquivos"

step "Instalando Thunar e utilitários..."
sudo pacman -S --needed --noconfirm \
    thunar \
    thunar-archive-plugin \
    thunar-volman \
    tumbler \
    gvfs \
    xarchiver \
    unzip \
    p7zip \
    unrar \
    tar \
    gzip \
    bzip2 \
    udisks2 \
    ntfs-3g

ok "Thunar e utilitários instalados (incluindo montagem de discos via udisks2)."
