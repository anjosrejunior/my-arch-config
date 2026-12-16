# ####################################################################################
# ///// ENTRADA DO USUÁRIO — INSTALL ARCH LINUX
# ####################################################################################
# Origem: my-setup/bootstrap.sh (blocos "GIT — PERFIL DO USUÁRIO" e
# "SELEÇÃO DE DRIVERS DE VÍDEO").
# Coleta interativa (nome/email do Git, driver NVIDIA e, com NVIDIA, o bootloader)
# usada pelos demais scripts, que são ativados no mesmo processo por install.sh.
# Também aceita GIT_NAME, GIT_EMAIL, NVIDIA_CHOICE e BOOTLOADER_CHOICE via ambiente.
# ####################################################################################

# Garante a biblioteca comum carregada (permite execução isolada do script).
[ -n "${MY_SETUP_COMMON_LOADED:-}" ] || . "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

# ####################################################################################
# ///// GIT — PERFIL DO USUÁRIO
# ####################################################################################

log "Configuração do Perfil do Git"

while [ -z "${GIT_NAME:-}" ]; do
    read -rp "Digite o seu Nome para o Git: " GIT_NAME
    if [ -z "${GIT_NAME:-}" ]; then
        warn "O nome não pode ficar em branco."
    elif [[ "${GIT_NAME}" =~ [[:cntrl:]] ]]; then
        warn "O nome contém caracteres de controle inválidos."
        GIT_NAME=""
    fi
done

while [ -z "${GIT_EMAIL:-}" ] || [[ "${GIT_EMAIL}" != *@* ]]; do
    read -rp "Digite o seu E-mail para o Git: " GIT_EMAIL
    if [ -z "${GIT_EMAIL:-}" ]; then
        warn "O e-mail não pode ficar em branco."
    elif [[ "${GIT_EMAIL}" != *@* ]]; then
        warn "E-mail inválido (deve conter '@')."
        GIT_EMAIL=""
    fi
done

ok "Perfil do Git coletado: $GIT_NAME <$GIT_EMAIL>"

# ####################################################################################
# ///// SELEÇÃO DE DRIVERS DE VÍDEO
# ####################################################################################

log "Seleção de perfil de drivers"

# Valida um valor pré-selecionado via ambiente (NVIDIA_CHOICE).
if [ -n "${NVIDIA_CHOICE:-}" ]; then
    case "${NVIDIA_CHOICE}" in
        1050ti|no_nvidia)
            ok "Opção pré-selecionada: ${NVIDIA_CHOICE}"
            ;;
        *)
            warn "NVIDIA_CHOICE inválido ('${NVIDIA_CHOICE}'). Escolha manualmente."
            NVIDIA_CHOICE=""
            ;;
    esac
fi

while [ -z "${NVIDIA_CHOICE:-}" ]; do
    echo "---------------------------------"
    echo "1) Sem drivers NVIDIA"
    echo "2) 1050ti (Drivers NVIDIA)"
    echo "---------------------------------"
    read -rp "Escolha uma opção [1 ou 2]: " OPTION

    case "${OPTION}" in
        1)
            NVIDIA_CHOICE="no_nvidia"
            ok "Opção selecionada: Sem drivers NVIDIA"
            ;;
        2)
            NVIDIA_CHOICE="1050ti"
            ok "Opção selecionada: Drivers NVIDIA (1050ti)"
            ;;
        *)
            warn "Opção inválida. Digite 1 ou 2."
            ;;
    esac
done

# ####################################################################################
# ///// SELEÇÃO DE BOOTLOADER
# ####################################################################################
# Usado por 08-nvidia-drivers.sh para gravar nvidia_drm.modeset=1 na linha de
# comando do kernel. Só é perguntado quando os drivers NVIDIA foram escolhidos.

if [ "${NVIDIA_CHOICE}" = "1050ti" ]; then
    log "Seleção de bootloader"

    # Valida um valor pré-selecionado via ambiente (BOOTLOADER_CHOICE).
    if [ -n "${BOOTLOADER_CHOICE:-}" ]; then
        case "${BOOTLOADER_CHOICE}" in
            systemd-boot|grub)
                ok "Opção pré-selecionada: ${BOOTLOADER_CHOICE}"
                ;;
            *)
                warn "BOOTLOADER_CHOICE inválido ('${BOOTLOADER_CHOICE}'). Escolha manualmente."
                BOOTLOADER_CHOICE=""
                ;;
        esac
    fi

    while [ -z "${BOOTLOADER_CHOICE:-}" ]; do
        echo "---------------------------------"
        echo "1) systemd-boot"
        echo "2) GRUB"
        echo "---------------------------------"
        read -rp "Escolha o bootloader [1 ou 2]: " OPTION

        case "${OPTION}" in
            1)
                BOOTLOADER_CHOICE="systemd-boot"
                ok "Opção selecionada: systemd-boot"
                ;;
            2)
                BOOTLOADER_CHOICE="grub"
                ok "Opção selecionada: GRUB"
                ;;
            *)
                warn "Opção inválida. Digite 1 ou 2."
                ;;
        esac
    done
fi
