#!/usr/bin/env bash
# ####################################################################################
# ///// INSTALL ARCH LINUX
# ####################################################################################
# Orquestrador de pós-instalação e configuração para Arch Linux + Hyprland.
# Este script NÃO executa configurações diretamente: ele apenas ativa (source),
# em ordem, os scripts temáticos localizados em my-setup/scripts/.
# ####################################################################################

set -Eeuo pipefail

# ---- Carrega a biblioteca comum (funções, checklist, sudo-refresh) ----
MY_SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$MY_SETUP_DIR/scripts/lib/common.sh"

# ---- Scripts temáticos executados em ordem ----
SCRIPTS=(
    "00-user-input.sh"
    "01-system-base.sh"
    "02-zsh-starship.sh"
    "03-network.sh"
    "04-security.sh"
    "05-git-aur.sh"
    "06-flatpak-setup.sh"
    "07-hyprland-session.sh"
    "08-nvidia-drivers.sh"
    "09-login-greetd.sh"
    "10-lock-screen.sh"
    "11-waybar-rofi.sh"
    "12-dunst.sh"
    "13-terminal-kitty.sh"
    "14-dark-theme.sh"
    "15-wallpaper.sh"
    "16-audio-pipewire.sh"
    "17-clipboard-screenshot.sh"
    "18-obs-studio.sh"
    "19-user-folders.sh"
    "20-thunar.sh"
    "21-viewers.sh"
    "22-rclone.sh"
    "23-dev-tools.sh"
    "24-flatpak-apps.sh"
)

SCRIPTS_DIR="$MY_SETUP_DIR/scripts"

# ---- Orquestração: ativa cada script no mesmo processo para manter o estado ----
for script in "${SCRIPTS[@]}"; do
    step "Executando $script..."
    . "$SCRIPTS_DIR/$script"
    ok "$script concluído."
done

# ####################################################################################
# ///// FIM
# ####################################################################################

log "Configuração concluída!"

finish_checklist
ok "Checklist salvo em: $CHECKLIST_FILE"

warn "Serviços de usuário (PipeWire, OBS Loopback, Obsidian Sync e polkit) NÃO foram ativados."
warn "Após o primeiro login gráfico, execute manualmente: ./post-install.sh (cria a chave SSH do GitHub e configura o rclone 'mydrive')."

REBOOT=""
while true; do
    read -rp "Reiniciar agora para aplicar as mudanças? [s/N]: " REBOOT
    case "${REBOOT:-}" in
        [sS]|[sS][iI][mM]|[yY]|[yY][eE][sS])
            ok "Reiniciando o sistema..."
            sudo shutdown -r now
            break
            ;;
        [nN]|[nN][ãaÃoO]|"")
            ok "Reinicialização adiada. Faça logout/login para aplicar as mudanças de sessão (zsh, docker, systemd --user)."
            break
            ;;
        *)
            warn "Resposta inválida. Use 's' (sim) ou 'n' (não)."
            ;;
    esac
done