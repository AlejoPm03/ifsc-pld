#!/usr/bin/env bash

set -euo pipefail

USB_ROOT="${1:-/media/sdb1-usb-SanDisk_Cruzer_F}"
TARGET="${USB_ROOT}/open-vhdl-portable.sh"

if [[ ! -d "${USB_ROOT}" ]]; then
  printf '[write-usb-launcher] ERROR: USB root does not exist: %s\n' "${USB_ROOT}" >&2
  exit 1
fi

printf '[write-usb-launcher] Writing launcher to %s\n' "${TARGET}"
printf '[write-usb-launcher] The generated launcher resolves its own directory at runtime,\n'
printf '[write-usb-launcher] so it does not depend on a fixed mount point on the college PC.\n'

printf '%s\n' \
  '#!/usr/bin/env bash' \
  'set -euo pipefail' \
  'printf "[usb-launcher] Resolving USB root from script location\n"' \
  'SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"' \
  'printf "[usb-launcher] Using portable workspace at %s/PLD-portable\n" "$SCRIPT_DIR"' \
  'ROOT="${SCRIPT_DIR}/PLD-portable"' \
  'if [[ ! -d "$ROOT" ]]; then' \
  '  printf "[usb-launcher] ERROR: Portable workspace not found: %s\n" "$ROOT" >&2' \
  '  exit 1' \
  'fi' \
  'cd "$ROOT"' \
  'printf "[usb-launcher] Launching portable VS Code session\n"' \
  'bash "$ROOT/tools/vhdl-portable.sh" open' \
  > "${TARGET}"

chmod +x "${TARGET}" 2>/dev/null || true

printf '[write-usb-launcher] Done\n'
echo "${TARGET}"
