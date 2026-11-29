# ####################################################################################
# ///// ARQUIVOS E VISUALIZAÇÃO — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "THUNAR E FERRAMENTAS DE ARQUIVOS",
# "VISUALIZADORES" e "RCLONE").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// PASTAS PADRÃO DO USUÁRIO
# ####################################################################################
# Downloads é a pasta padrão de navegadores (ex.: Zen) e do Thunar. Criamos aqui para
# que ela exista desde o primeiro login, sem depender de o app criá-la.

log "Pastas padrão do usuário"

step "Criando pasta Downloads..."
mkdir -p "$HOME/Downloads"
ok "Pasta $HOME/Downloads disponível."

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

# ####################################################################################
# ///// VISUALIZADORES
# ####################################################################################

log "Visualizadores (Mpv, Feh, FFmpeg)"

step "Instalando mpv, ffmpeg e feh..."
sudo pacman -S --needed --noconfirm mpv ffmpeg feh

ok "Visualizadores instalados."

# ####################################################################################
# ///// RCLONE
# ####################################################################################

log "Rclone"

step "Instalando rclone..."
sudo pacman -S --needed --noconfirm rclone

ok "Rclone instalado."