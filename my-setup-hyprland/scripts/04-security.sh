# ####################################################################################
# ///// SEGURANÇA (UFW + GNOME KEYRING) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "FIREWALL" e "KEYRING").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// FIREWALL
# ####################################################################################

log "Configuração do Firewall (UFW)"

step "Instalando UFW..."
sudo pacman -S --needed --noconfirm ufw

step "Habilitando serviço no Systemd..."
sudo systemctl enable --now ufw.service

step "Definindo regras padrão..."
sudo ufw default deny incoming
sudo ufw default allow outgoing

step "Ativando firewall..."
sudo ufw --force enable

ok "Firewall configurado e ativado."

# ####################################################################################
# ///// KEYRING
# ####################################################################################

log "GNOME Keyring"

step "Instalando GNOME Keyring e libsecret..."
sudo pacman -S --needed --noconfirm gnome-keyring libsecret

step "Ativando Sockets do Gnome-Keyring no Systemd (Global)..."
systemctl --global enable gnome-keyring-daemon.socket

ok "GNOME Keyring ativado com sucesso."
