# Segmento del prompt derecho. Lee los metadatos del proyecto.
_dotfiles_harness_precmd() {
  emulate -L zsh
  local dir=${PWD:A} user_home=${HOME:A}
  local -a harnesses icons
  local -A agents
  local harness_color agent_color
  local version
  local version_pattern='^[0-9]+([.][0-9]+)*([-+][0-9A-Za-z.-]+)*$'

  # Algunos temas reconstruyen RPROMPT en su propio precmd.
  RPROMPT=${RPROMPT#"${_dotfiles_hud_prefix:-}"}
  _dotfiles_hud_prefix=''

  while [[ $dir != / && $dir != $user_home ]]; do
    if [[ -f $dir/.microharness/install.json || -f $dir/.microharness/sdd.py ]]; then
      harnesses+=(MicroSDD)
      if [[ -f $dir/.microharness/sdd.py && -r $dir/.microharness/sdd.py ]]; then
        version=$(command sed -nE -e '/^__version__[[:space:]]*=/!d' \
          -e "s/^[^=]*=[[:space:]]*(['\"])([^'\"]+)\\1[[:space:]]*(#.*)?$/\\2/p" \
          -e q "$dir/.microharness/sdd.py" 2>/dev/null)
        [[ $version =~ $version_pattern ]] && harnesses[-1]+=" v$version"
      fi
    fi
    if [[ -f $dir/.codeconductor/install-state.json || -f $dir/.codeconductor/config.yml ]]; then
      harnesses+=(CodeConductor)
      if [[ -f $dir/.codeconductor/install-state.json ]] && (( $+commands[jq] )); then
        version=$(command jq -r '.harnessVersion | strings' "$dir/.codeconductor/install-state.json" 2>/dev/null) || version=''
        [[ $version =~ $version_pattern ]] && harnesses[-1]+=" v$version"
      fi
    fi

    [[ -f $dir/CLAUDE.md || -d $dir/.claude ]] && agents[claude]=1
    [[ -d $dir/.muse ]] && agents[muse]=1
    [[ -d $dir/.agent/workflows || -d $dir/.agent/rules ||
       -d $dir/.agents/workflows || -d $dir/.agents/rules ||
       -f $dir/.agents/mcp_config.json ]] && agents[agy]=1
    [[ -d $dir/.cursor || -f $dir/.cursorrules ]] && agents[cursor]=1
    [[ -f $dir/.codex/config.toml || -f $dir/.codex/AGENTS.md ||
       -d $dir/.codex/agents || -d $dir/.codex/skills ||
       -d $dir/.codex/prompts || -f $dir/.codex/hooks.json ]] && agents[codex]=1

    [[ -e $dir/.git || ${#harnesses} -gt 0 ]] && break
    dir=${dir:h}
  done

  [[ -n ${agents[claude]-} ]] && icons+=('✳')
  [[ -n ${agents[muse]-} ]] && icons+=('♫')
  [[ -n ${agents[agy]-} ]] && icons+=('△')
  [[ -n ${agents[cursor]-} ]] && icons+=('➤')
  [[ -n ${agents[codex]-} ]] && icons+=('⌘')

  if (( ${#harnesses} )); then
    zstyle -s ':dotfiles:harness-hud' harness-color harness_color || harness_color=cyan
    _dotfiles_hud_prefix="%F{${harness_color}}${(j: + :)harnesses}%f"
  fi
  if (( ${#icons} )); then
    zstyle -s ':dotfiles:harness-hud' agent-color agent_color || agent_color=magenta
    _dotfiles_hud_prefix+="${_dotfiles_hud_prefix:+ }%F{${agent_color}}${(j: :)icons}%f"
  fi
  if [[ -n $_dotfiles_hud_prefix ]]; then
    _dotfiles_hud_prefix+="${RPROMPT:+ }"
    RPROMPT="$_dotfiles_hud_prefix$RPROMPT"
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _dotfiles_harness_precmd
