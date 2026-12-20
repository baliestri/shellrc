#!/usr/bin/env zsh
# Core environment variables and PATH.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Nix only hooks itself into bash, so load its profile script here
# (single-user install first, then multi-user).
for _hook in \
  "${HOME}/.nix-profile/etc/profile.d/nix.sh" \
  /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh; do
  if [[ -r "${_hook}" ]]; then
    emulate sh -c 'source "${_hook}"'
    break
  fi
done
unset _hook

# Deduplicate PATH and FPATH
typeset -gU cdpath fpath mailpath path

# WSL: the appended Windows PATH sits on a slow mount, and syntax highlighting searches it
# on every unknown word, which lags typing. Drop those entries.
[[ -n "${WSL_DISTRO_NAME:-}" ]] && path=(${path:#/mnt/[a-z]/*})

# Resolve DOTNET_ROOT from an existing installation if not already set.
if [[ -z "${DOTNET_ROOT:-}" ]]; then
  for _dotnet_dir in \
    "${XDG_DATA_HOME}/mise/dotnet-root" \
    "${HOME}/.dotnet"; do
    if [[ -x "${_dotnet_dir}/dotnet" ]]; then
      export DOTNET_ROOT="${_dotnet_dir}"
      break
    fi
  done
  unset _dotnet_dir
fi

# Resolve ANDROID_SDK_ROOT from an existing installation if not already set.
if [[ -z "${ANDROID_SDK_ROOT:-}" && -d "${HOME}/.android/SDK" ]]; then
  export ANDROID_SDK_ROOT="${HOME}/.android/SDK"
fi
if [[ -n "${ANDROID_SDK_ROOT:-}" && -z "${ANDROID_HOME:-}" ]]; then
  export ANDROID_HOME="${ANDROID_SDK_ROOT}"
fi

for _dir in \
  "${HOME}/.local/bin" \
  "${HOME}/.local/sbin" \
  "${HOME}/.local/share/pnpm" \
  "${DOTNET_ROOT:-}" \
  "${HOME}/.dotnet/tools" \
  "${ANDROID_SDK_ROOT:+${ANDROID_SDK_ROOT}/cmdline-tools/tools/bin}" \
  "${ANDROID_SDK_ROOT:+${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin}"; do
  [[ -n "${_dir}" && -d "${_dir}" ]] && path=("${_dir}" $path)
done
unset _dir

# Editor fallback chain
if (( $+commands[hx] )); then
  export EDITOR="hx"
elif (( $+commands[nvim] )); then
  export EDITOR="nvim"
elif (( $+commands[vim] )); then
  export EDITOR="vim"
elif (( $+commands[nano] )); then
  export EDITOR="nano"
else
  export EDITOR="vi"
fi
export VISUAL="${EDITOR}"

# Pager fallback chain
export LESS="-g -i -M -R -S -w -X -z-4"
if (( $+commands[bat] )); then
  export PAGER="bat --style=plain --paging=always"
else
  export PAGER="less"
fi

# SSH agent provided by pinentry-for-windows, when its socket exists
[[ -e "/run/user/${UID}/pfw/S.ssh-agent" ]] && export SSH_AUTH_SOCK="/run/user/${UID}/pfw/S.ssh-agent"

# Silence the "external compose provider" warning from `podman compose`
(( $+commands[podman-compose] )) && export PODMAN_COMPOSE_WARNING_LOGS=false

export CLICOLOR=1
export COLORTERM="truecolor"
export BLOCK_SIZE="human-readable"
