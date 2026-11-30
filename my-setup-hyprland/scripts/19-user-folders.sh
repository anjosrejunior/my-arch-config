# ####################################################################################
# ///// PASTAS PADRÃO DO USUÁRIO — INSTALL ARCH LINUX
# ####################################################################################
# Cria as pastas padrão do usuário (ex.: Downloads, usada pelo Zen e pelo Thunar).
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
