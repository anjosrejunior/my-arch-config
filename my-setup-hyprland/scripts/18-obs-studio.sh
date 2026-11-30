# ####################################################################################
# ///// OBS STUDIO E LOOPBACK (V4L2LOOPBACK) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (bloco "OBS STUDIO & LOOPBACK").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// OBS STUDIO & LOOPBACK
# ####################################################################################

log "OBS Studio e v4l2loopback"

step "Instalando OBS Studio e v4l2loopback..."
sudo pacman -S --needed --noconfirm obs-studio v4l2loopback-dkms

step "Configurando parâmetros do v4l2loopback no kernel..."
echo 'options v4l2loopback video_nr=10 card_label="OBS Virtual Camera" exclusive_caps=1' | sudo tee /etc/modprobe.d/v4l2loopback.conf > /dev/null
echo 'v4l2loopback' | sudo tee /etc/modules-load.d/v4l2loopback.conf > /dev/null
ok "Parâmetros do v4l2loopback salvos em /etc/modprobe.d/ e /etc/modules-load.d/"

step "Criando diretório de destino dos binários..."
mkdir -p "$BIN_DST_DIR"

step "Copiando script do OBS Loopback..."
if [ -f "$COMMON_DIR/obs/obs-v4l2loopback.sh" ]; then
    # Preserva a extensão .sh no código-fonte para que editores (ex: Zed) identifiquem a sintaxe e o ícone do Shell Script.
    # No destino ($BIN_DST_DIR), a extensão é removida para seguir a convenção POSIX/Linux de comandos binários
    # e simplificar a chamada no Systemd e no terminal (ex: rodar apenas 'obs-v4l2loopback' em vez de 'obs-v4l2loopback.sh').
    cp "$COMMON_DIR/obs/obs-v4l2loopback.sh" "$BIN_DST_DIR/obs-v4l2loopback"
    chmod +x "$BIN_DST_DIR/obs-v4l2loopback"
    ok "obs-v4l2loopback.sh copiado e tornado executável em $BIN_DST_DIR/obs-v4l2loopback"
else
    warn "obs-v4l2loopback.sh não encontrado em $COMMON_DIR/obs/"
fi

# O registro e a ativação do serviço de usuário obs-v4l2loopback (cópia do
# .service + systemctl --user) são feitos no post-install.sh, pois dependem de
# uma sessão gráfica ativa.
ok "OBS Studio e v4l2loopback instalados e configurados."
