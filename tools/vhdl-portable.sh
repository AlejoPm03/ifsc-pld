#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORTABLE_DIR="${ROOT_DIR}/.portable-vscode"
USER_DATA_DIR="${PORTABLE_DIR}/user-data"
EXTENSIONS_DIR="${PORTABLE_DIR}/extensions"
GLOBAL_STORAGE_DIR="${USER_DATA_DIR}/User/globalStorage"
BIN_DIR="${PORTABLE_DIR}/bin"
TOOLS_DIR="${PORTABLE_DIR}/tools"

LOCAL_VSCODE_USER_DIR="${HOME}/.config/Code/User"
LOCAL_VSCODE_EXT_DIR="${HOME}/.vscode/extensions"
EXTENSION_GLOBS=(
  "sigasi.sigasi-visual-hdl-*"
  "Lramseyer.vaporview-*"
  "lramseyer.vaporview-*"
)
SIGASI_STORAGE_NAME="sigasi.sigasi-visual-hdl"

usage() {
  cat <<'EOF'
Usage:
  tools/vhdl-portable.sh prepare
  tools/vhdl-portable.sh open
  tools/vhdl-portable.sh status

Commands:
  prepare  Copy minimal VS Code state for a portable VHDL session.
  open     Launch VS Code with isolated user-data and extensions directories.
  status   Show which portable assets are available.

Environment overrides:
  CODE_BIN                Path to the VS Code executable. Default: code
  LOCAL_VSCODE_USER_DIR   Source VS Code user dir. Default: ~/.config/Code/User
  LOCAL_VSCODE_EXT_DIR    Source VS Code extensions dir. Default: ~/.vscode/extensions

Notes:
  - This intentionally copies only a minimal setup: settings, keybindings,
    the Sigasi/VaporView extensions, and Sigasi globalStorage.
  - GHDL stays Docker-backed in this repo's Makefiles.
  - VaporView is the preferred waveform viewer inside VS Code.
  - If VaporView is unavailable, a native Surfer binary/AppImage can be placed
    at .portable-vscode/tools/surfer as a fallback.
EOF
}

log() {
  printf '[vhdl-portable] %s\n' "$*"
}

fail() {
  printf '[vhdl-portable] ERROR: %s\n' "$*" >&2
  exit 1
}

ensure_dirs() {
  mkdir -p "${USER_DATA_DIR}/User" "${GLOBAL_STORAGE_DIR}" "${EXTENSIONS_DIR}" "${BIN_DIR}" "${TOOLS_DIR}"
}

write_helper_bins() {
  cat > "${BIN_DIR}/ghdl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
exec docker run --rm -v "$PWD:/work" -w /work ghdl/ghdl:latest ghdl "$@"
EOF
  chmod +x "${BIN_DIR}/ghdl"

  cat > "${BIN_DIR}/surfer" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORTABLE_SURFER="${SCRIPT_DIR}/../tools/surfer"

if [[ -x "${PORTABLE_SURFER}" ]]; then
  exec "${PORTABLE_SURFER}" "$@"
fi

if command -v surfer >/dev/null 2>&1; then
  exec surfer "$@"
fi

if command -v xdg-open >/dev/null 2>&1; then
  xdg-open "https://app.surfer-project.org/" >/dev/null 2>&1 &
  exit 0
fi

echo "No native surfer binary found. Put one at .portable-vscode/tools/surfer." >&2
echo "Fallback browser opening is also unavailable." >&2
exit 1
EOF
  chmod +x "${BIN_DIR}/surfer"

  cat > "${BIN_DIR}/waveview" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

if command -v code >/dev/null 2>&1; then
  echo "Open the waveform in VS Code using VaporView." >&2
  echo "Fallback order if VaporView is unavailable: native Surfer, then Surfer Web." >&2
fi

exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/surfer" "$@"
EOF
  chmod +x "${BIN_DIR}/waveview"
}

copy_if_exists() {
  local src="$1"
  local dst="$2"
  if [[ -e "${src}" ]]; then
    rm -rf "${dst}"
    cp -a "${src}" "${dst}"
  fi
}

prepare_portable_state() {
  log "Preparing isolated VS Code data under ${PORTABLE_DIR}"
  ensure_dirs
  write_helper_bins

  log "Copying VS Code user settings"
  copy_if_exists "${LOCAL_VSCODE_USER_DIR}/settings.json" "${USER_DATA_DIR}/User/settings.json"
  copy_if_exists "${LOCAL_VSCODE_USER_DIR}/keybindings.json" "${USER_DATA_DIR}/User/keybindings.json"

  if [[ -d "${LOCAL_VSCODE_USER_DIR}/snippets" ]]; then
    copy_if_exists "${LOCAL_VSCODE_USER_DIR}/snippets" "${USER_DATA_DIR}/User/snippets"
  fi

  copy_if_exists \
    "${LOCAL_VSCODE_USER_DIR}/globalStorage/${SIGASI_STORAGE_NAME}" \
    "${GLOBAL_STORAGE_DIR}/${SIGASI_STORAGE_NAME}"

  log "Copying portable extensions"
  local found_extensions=0
  shopt -s nullglob
  local ext_glob
  local ext_dir
  for ext_glob in "${EXTENSION_GLOBS[@]}"; do
    for ext_dir in "${LOCAL_VSCODE_EXT_DIR}"/${ext_glob}; do
      found_extensions=1
      copy_if_exists "${ext_dir}" "${EXTENSIONS_DIR}/$(basename "${ext_dir}")"
    done
  done
  shopt -u nullglob

  if [[ "${found_extensions}" -eq 0 ]]; then
    printf '[vhdl-portable] Warning: no portable VHDL viewer/editor extensions were found in %s.\n' "${LOCAL_VSCODE_EXT_DIR}" >&2
  fi

  cat <<EOF
Prepared portable VS Code state in:
  ${PORTABLE_DIR}

Next step:
  tools/vhdl-portable.sh open
EOF
}

open_portable_code() {
  log "Opening portable VS Code session"
  ensure_dirs
  write_helper_bins

  local code_bin="${CODE_BIN:-code}"
  if ! command -v "${code_bin}" >/dev/null 2>&1; then
    fail "VS Code executable not found in PATH: ${code_bin}"
  fi

  if [[ ! -d "${EXTENSIONS_DIR}" ]]; then
    fail "Portable extensions directory is missing: ${EXTENSIONS_DIR}"
  fi

  if [[ ! -f "${USER_DATA_DIR}/User/settings.json" ]]; then
    log "Portable settings.json not found. Continuing with an empty VS Code user profile."
  fi

  log "Workspace: ${ROOT_DIR}"
  log "User data dir: ${USER_DATA_DIR}"
  log "Extensions dir: ${EXTENSIONS_DIR}"
  log "Preferred waveform viewer: VaporView"
  log "Fallback viewer: Surfer native binary or Surfer Web"
  log "GHDL flow: Docker-backed Makefiles in this repository"

  PATH="${BIN_DIR}:${PATH}" \
    "${code_bin}" "${ROOT_DIR}" \
      --new-window \
      --user-data-dir "${USER_DATA_DIR}" \
      --extensions-dir "${EXTENSIONS_DIR}"
}

show_status() {
  ensure_dirs

  echo "Portable root: ${PORTABLE_DIR}"
  echo "User data:     ${USER_DATA_DIR}"
  echo "Extensions:    ${EXTENSIONS_DIR}"
  echo
  echo "Copied files:"

  if [[ -f "${USER_DATA_DIR}/User/settings.json" ]]; then
    echo "  - settings.json"
  fi
  if [[ -f "${USER_DATA_DIR}/User/keybindings.json" ]]; then
    echo "  - keybindings.json"
  fi
  if [[ -d "${GLOBAL_STORAGE_DIR}/${SIGASI_STORAGE_NAME}" ]]; then
    echo "  - Sigasi globalStorage"
  fi

  local matched=0
  shopt -s nullglob
  local ext_glob
  local ext_dir
  for ext_glob in "${EXTENSION_GLOBS[@]}"; do
    for ext_dir in "${EXTENSIONS_DIR}"/${ext_glob}; do
      matched=1
      echo "  - $(basename "${ext_dir}")"
    done
  done
  shopt -u nullglob

  if [[ "${matched}" -eq 0 ]]; then
    echo "  - no portable VHDL extensions copied yet"
  fi

  echo "  - preferred viewer: VaporView in VS Code"

  if [[ -x "${TOOLS_DIR}/surfer" ]]; then
    echo "  - fallback viewer: native portable surfer binary present"
  else
    echo "  - fallback viewer: native portable surfer binary missing"
  fi
}

main() {
  local cmd="${1:-}"
  case "${cmd}" in
    prepare)
      prepare_portable_state
      ;;
    open)
      open_portable_code
      ;;
    status)
      show_status
      ;;
    *)
      usage
      exit 1
      ;;
  esac
}

main "${@}"
