#!/usr/bin/env bash
set -euo pipefail

ROOT="$(dirname "$(readlink -f "$0")")/.."
cd "$ROOT"

export ANSIBLE_CONFIG="$ROOT/ansible.cfg"
# Silencia o CryptographyDeprecationWarning (DSA) emitido pelo próprio ansible-core.
export PYTHONWARNINGS="ignore:DSA is deprecated${PYTHONWARNINGS:+,$PYTHONWARNINGS}"

os_id=""
if [ -r /etc/os-release ]; then
  os_id="$(. /etc/os-release && echo "${ID:-}")"
fi

if [ "$(uname -s)" = "Darwin" ] || [ "$os_id" = "arch" ] || [ "$os_id" = "void" ]; then
  # Máquina de desenvolvimento: deploy remoto no servidor.
  ansible-playbook -e "ansible_port=${STREAM_PORT:-2200} ansible_python_interpreter=/usr/bin/python3" "$ROOT/ansible/playbook.yml" -i "${STREAM_HOST:-tyche}," "$@"
else
  # No próprio servidor: execução local.
  ansible-playbook --connection=local -e "ansible_python_interpreter=/usr/bin/python3" "$ROOT/ansible/playbook.yml" -i localhost, "$@"
fi
