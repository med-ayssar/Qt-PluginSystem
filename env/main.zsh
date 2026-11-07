# Source from this repository: source env/main.zsh
# Pulls clangd and the C++ compiler out of the Nix dev shell.
# Neovim reads CLANGD and CXX. clangd runs that compiler to learn its
# default headers. The wrapper applies Qt, Boost, and libc++ only when
# NIX_CFLAGS_COMPILE and the host role are set. Start Neovim from this shell.

if [[ "${ZSH_EVAL_CONTEXT:-}" != *:file ]]; then
  print -u2 "Source this file: source env/main.zsh"
  return 1 2>/dev/null || exit 1
fi

env_file=${${(%):-%x}:A}
repo=${env_file:h:h}

shell_env=$(
  cd "$repo" && nix develop . -c bash -c '
    printf "CLANGD %s\n" "$(command -v clangd || true)"
    printf "CXX %s\n" "${CXX:-}"
    printf "CLANGXX %s\n" "$(command -v clang++ || true)"
    printf "CFLAGS %s\n" "$NIX_CFLAGS_COMPILE"
    for name in ${!NIX_CC_WRAPPER_TARGET_HOST_*}; do
      printf "HOST %s %s\n" "$name" "${!name}"
    done
  '
)

CLANGD=""
CXX=""
CLANGXX=""
NIX_CFLAGS_COMPILE=""
while IFS= read -r line; do
  case "$line" in
  CLANGD\ *)
    CLANGD=${line#CLANGD }
    ;;
  CXX\ *)
    CXX=${line#CXX }
    ;;
  CLANGXX\ *)
    CLANGXX=${line#CLANGXX }
    ;;
  CFLAGS\ *)
    NIX_CFLAGS_COMPILE=${line#CFLAGS }
    ;;
  HOST\ *)
    rest=${line#HOST }
    name=${rest%% *}
    value=${rest#* }
    export "$name=$value"
    ;;
  esac
done <<< "$shell_env"

if [[ -z "$CLANGD" || ! -x "$CLANGD" ]]; then
  print -u2 "Nix clangd was not found. Run this from the pluginSystems checkout."
  return 1
fi
if [[ -n "$CLANGXX" && -x "$CLANGXX" ]]; then
  export CLANGXX
  if [[ -z "$CXX" ]]; then
    CXX=$CLANGXX
  fi
fi
if [[ -z "$CXX" || ! -x "$CXX" ]]; then
  print -u2 "Nix C++ compiler was not found. Run this from the pluginSystems checkout."
  return 1
fi

export CLANGD CXX NIX_CFLAGS_COMPILE
print "CLANGD=$CLANGD"
print "CXX=$CXX"
if [[ -n "${CLANGXX:-}" ]]; then
  print "CLANGXX=$CLANGXX"
fi
