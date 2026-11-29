# ####################################################################################
# ///// APLICATIVOS (FLATPAK) — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "APPS", "CODE EDITOR (ZED)",
# "NAVEGADORES", "ANKI" e "OBSIDIAN").
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// APPS
# ####################################################################################

log "Validação de Sistema e Instalação de Flatpaks"

# Lista de pacotes (instalados em uma única chamada bulk ao Flathub para
# reduzir a carga no servidor e evitar timeouts em máquinas mais simples).
FLATPAKS=(
    dev.zed.Zed
    io.dbeaver.DBeaverCommunity
    com.discordapp.Discord
    com.spotify.Client
    net.ankiweb.Anki
    app.zen_browser.zen
    md.obsidian.Obsidian
    com.calibre_ebook.calibre
    it.mijorus.gearlever
    com.google.Chrome
)

# Limites de tentativas: evitam loop infinito (ICMP pode ser bloqueado e erros não-rede
# do flatpak não se resolvem sozinhos).
FLATPAK_MAX_TRIES=5
NETWORK_MAX_TRIES=12   # 12 x 10s = 2 minutos

# Checa conexão com o Flathub via HTTPS (ping é bloqueado em algumas redes)
check_network() {
    step "Verificando conexão com o Flathub..."
    local tentativa
    for tentativa in $(seq 1 "$NETWORK_MAX_TRIES"); do
        if curl -fsS -m 10 -o /dev/null https://dl.flathub.org/repo/flathub.flatpakrepo; then
            ok "Conexão com o Flathub estabelecida!"
            return 0
        fi
        warn "Flathub inacessível (tentativa $tentativa/$NETWORK_MAX_TRIES). Aguardando 10 segundos..."
        sleep 10
    done
    err "Flathub inacessível após $NETWORK_MAX_TRIES tentativas. Verifique a rede e rode o install.sh novamente."
    return 1
}

# Checa se há espaço livre em disco (Mínimo de 5GB livres na / ou no /var)
check_disk_space() {
    step "Verificando espaço em disco..."
    local min_space_gb=5
    # Obtém o espaço livre em KB no diretório de instalação do Flatpak (geralmente /var)
    local free_space_kb=$(df -k /var | awk 'NR==2 {print $4}')
    local free_space_gb=$((free_space_kb / 1024 / 1024))

    if [ "$free_space_gb" -lt "$min_space_gb" ]; then
        warn "Pouco espaço em disco! Apenas ${free_space_gb}GB disponíveis (Mínimo recomendado: ${min_space_gb}GB)."
        return 1
    fi

    ok "Espaço em disco OK: ${free_space_gb}GB disponíveis."
    return 0
}

# Executa as checagens preventivas
check_network || { err "Instalação dos Flatpaks abortada: sem acesso ao Flathub."; exit 1; }

if ! check_disk_space; then
    warn "Instalação abortada para evitar falhas por falta de espaço em disco."
    exit 1
fi

# Retenta a instalação em bulk (o flatpak retoma de onde parou), com limite de tentativas
step "Iniciando a instalação dos pacotes Flatpak..."
attempt=1

until flatpak install --assumeyes flathub "${FLATPAKS[@]}"; do
    if [ "$attempt" -ge "$FLATPAK_MAX_TRIES" ]; then
        err "Falha ao instalar os Flatpaks após $FLATPAK_MAX_TRIES tentativas. Verifique os IDs e a rede e rode o install.sh novamente."
        exit 1
    fi

    warn "Falha na instalação dos Flatpaks (tentativa $attempt/$FLATPAK_MAX_TRIES)."
    check_network || exit 1

    attempt=$((attempt + 1))
    echo "Reiniciando a instalação de onde parou em 5 segundos..."
    sleep 5
done

ok "Todos os aplicativos Flatpak foram instalados com sucesso!"

# ####################################################################################
# ///// CONFIGURAÇÃO PÓS-INSTALAÇÃO DOS FLATPAKS
# ####################################################################################
# Os flatpaks acima já foram instalados em bulk. As seções a seguir aplicam
# apenas as permissões, overrides e scripts específicos de cada aplicativo.

# ####################################################################################
# ///// CODE EDITOR (ZED)
# ####################################################################################

log "Zed (Code Editor)"

ZED_CONFIG_DIR="$HOME/.var/app/dev.zed.Zed/config/zed"
SOURCE_ZED_SETTINGS="$COMMON_DIR/zed/settings.json"
TARGET_ZED_SETTINGS="$ZED_CONFIG_DIR/settings.json"

if [ -f "$SOURCE_ZED_SETTINGS" ]; then
    step "Copiando configurações do Zed..."
    # Cria a estrutura de pastas do Flatpak caso não exista
    mkdir -p "$ZED_CONFIG_DIR"
    cp "$SOURCE_ZED_SETTINGS" "$TARGET_ZED_SETTINGS"
    ok "settings.json copiado para $TARGET_ZED_SETTINGS"
else
    warn "settings.json não encontrado em $SOURCE_ZED_SETTINGS"
fi

ok "Zed configurado."

# ####################################################################################
# ///// NAVEGADORES
# ####################################################################################

log "Navegadores (Chrome e Zen)"

step "Aplicando permissões e tema no Zen Browser e Chrome..."
SHARED_DIR="$HOME/flatpaks-share"
mkdir -p "$SHARED_DIR"
sudo flatpak override --env=GTK_THEME=Materia-dark app.zen_browser.zen
sudo flatpak override --filesystem="$SHARED_DIR" app.zen_browser.zen
sudo flatpak override --filesystem="$SHARED_DIR" com.google.Chrome

ok "Navegadores configurados."

# ####################################################################################
# ///// ANKI
# ####################################################################################

log "Anki"

step "Configurando diretório de dados do Anki..."
mkdir -p "$HOME/Documents/anki/"
flatpak override --user --filesystem="$HOME/Documents/anki" net.ankiweb.Anki || warn "Falha ao configurar filesystem do Anki."
flatpak override --user --env=ANKI_BASE="$HOME/Documents/anki" net.ankiweb.Anki || warn "Falha ao configurar ANKI_BASE."

ok "Anki configurado."

# ####################################################################################
# ///// OBSIDIAN
# ####################################################################################

log "Obsidian"

step "Criando diretórios necessários..."
mkdir -p "$HOME/Documents/ocarina-of-time/"
mkdir -p "$HOME/scripts/"
mkdir -p "$BIN_DST_DIR"

step "Concedendo acesso ao Vault no Flatpak..."
flatpak override --user --filesystem="$HOME/Documents/ocarina-of-time" md.obsidian.Obsidian || warn "Falha ao configurar filesystem do Obsidian."

step "Copiando script de sincronização do Rclone..."
if [ -f "$COMMON_DIR/obsidian-rclone/sync-obsidian.sh" ]; then
    # Preserva a extensão .sh no código-fonte para que editores identifiquem a sintaxe e o ícone do Shell Script.
    # No destino ($BIN_DST_DIR), a extensão é removida para seguir a convenção POSIX/Linux de comandos binários
    # e simplificar a chamada no Systemd e no terminal (ex: rodar apenas 'sync-obsidian' em vez de 'sync-obsidian.sh').
    cp "$COMMON_DIR/obsidian-rclone/sync-obsidian.sh" "$BIN_DST_DIR/sync-obsidian"
    chmod +x "$BIN_DST_DIR/sync-obsidian"
    ok "sync-obsidian.sh copiado para $BIN_DST_DIR/sync-obsidian"
else
    warn "sync-obsidian.sh não encontrado em $COMMON_DIR/obsidian-rclone/"
fi

# O registro e a ativação do serviço de usuário obsidian-sync (cópia do .service
# + systemctl --user) são feitos no post-install.sh, pois dependem de uma sessão
# gráfica ativa.
ok "Obsidian e sincronização configurados."