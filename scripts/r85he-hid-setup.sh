#!/usr/bin/env bash
#
# r85he-hid-setup.sh
#
# Dá ao seu usuário acesso de leitura/escrita aos dispositivos HID do
# teclado R85HE (vendor 3151, product 5029) via /dev/hidraw*, sem precisar
# de sudo para usar o software que conversa com o teclado.
#
# O que este script faz:
#   1. Cria o grupo "r85he" (se não existir).
#   2. Adiciona o seu usuário a esse grupo.
#   3. Cria a regra udev que dá ao grupo "r85he" acesso aos
#      dispositivos /dev/hidraw* com idVendor 3151 e idProduct 5029.
#   4. Recarrega as regras udev e reaplica aos dispositivos HID.
#
# Uso:
#   sudo ./r85he-hid-setup.sh
#
# Depois de rodar, faça LOGOUT e LOGIN (ou reinicie). A troca de grupo
# só vale numa sessão nova. Reconectar o teclado não basta.
#
# Para verificar depois do login:
#   ls -l /dev/hidraw*     -> nós do R85HE com grupo "r85he"
#   groups                 -> "r85he" deve aparecer na lista
#
# Para desfazer:
#   sudo rm /etc/udev/rules.d/99-r85he.rules
#   sudo gpasswd -d <seu-usuario> r85he
#   sudo udevadm control --reload-rules && sudo udevadm trigger

set -euo pipefail

VENDOR_ID="3151"          # idVendor do R85HE (HID_ID=0003:00003151:00005029)
PRODUCT_ID="5029"         # idProduct do R85HE
GROUP_NAME="r85he"
RULE_FILE="/etc/udev/rules.d/99-r85he.rules"

# Usuário real que chamou o sudo (e não "root")
TARGET_USER="${SUDO_USER:-}"

if [[ "$EUID" -ne 0 ]]; then
    echo "Erro: rode este script com sudo." >&2
    echo "Exemplo: sudo $0" >&2
    exit 1
fi

if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
    echo "Erro: não foi possível identificar o usuário. Rode com sudo a partir do seu usuário normal." >&2
    exit 1
fi

echo "==> Criando grupo '$GROUP_NAME' (se não existir)"
groupadd -f "$GROUP_NAME"

echo "==> Adicionando '$TARGET_USER' ao grupo '$GROUP_NAME'"
usermod -aG "$GROUP_NAME" "$TARGET_USER"

echo "==> Escrevendo regra udev em $RULE_FILE"
cat > "$RULE_FILE" <<EOF
SUBSYSTEM=="hidraw", ATTRS{idVendor}=="$VENDOR_ID", ATTRS{idProduct}=="$PRODUCT_ID", MODE="0660", GROUP="$GROUP_NAME", TAG-="uaccess"
EOF

echo "==> Recarregando regras udev"
udevadm control --reload-rules

echo "==> Reaplicando regras aos dispositivos HID"
udevadm trigger --action=add --subsystem-match=hidraw

echo
echo "Pronto. Agora faça LOGOUT e LOGIN (ou reinicie)."
echo "Depois, confira com: ls -l /dev/hidraw*  e  groups"
