#!/usr/bin/env zsh
emulate -LR zsh
setopt errexit nounset
source "${0:A:h:h}/config/zsh/harness-hud.zsh"

tmp=$(mktemp -d)
trap 'cd / && rm -rf -- "$tmp"' EXIT
HOME="$tmp/home"
repo="$HOME/proyecto con espacios"
mkdir -p "$HOME/.muse" "$repo"/{.git,.agents/skills,src/lib} "$HOME/otro"
touch "$repo/AGENTS.md"
RPROMPT='tema %~'
PROMPT='%? > '

check_prompt() {
  _dotfiles_harness_precmd
  if [[ $RPROMPT != "$1" || $PROMPT != '%? > ' ]]; then
    print -u2 -r -- "En $PWD: se esperaba [$1], se obtuvo [$RPROMPT]"
    return 1
  fi
}

cd "$repo/src/lib"
check_prompt 'tema %~'
mkdir -p "$repo"/{.microharness,.agents/workflows,.codex}
touch "$repo"/{.microharness/sdd.py,CLAUDE.md,.codex/config.toml}
check_prompt '%F{cyan}MicroSDD%f %F{magenta}✳ △ ⌘%f tema %~'

mkdir -p "$repo"/{.codeconductor,.cursor,.muse}
touch "$repo/.codeconductor/install-state.json"
both='%F{cyan}MicroSDD + CodeConductor%f %F{magenta}✳ ♫ △ ➤ ⌘%f'
check_prompt "$both tema %~"
check_prompt "$both tema %~"

# Las versiones pertenecen al arnés local, incluso si el CLI tiene otra.
print -r -- '{"schemaVersion":1,"cliVersion":"9.0.0","harnessVersion":"1.7.0"}' > "$repo/.codeconductor/install-state.json"
print -r -- "__version__ = '1.2.0-rc.1'" > "$repo/.microharness/sdd.py"
both='%F{cyan}MicroSDD v1.2.0-rc.1 + CodeConductor v1.7.0%f %F{magenta}✳ ♫ △ ➤ ⌘%f'
check_prompt "$both tema %~"

# Una actualización local se refleja sin cambiar de carpeta.
print -r -- '__version__ = "1.3.0"' > "$repo/.microharness/sdd.py"
print -r -- '{"harnessVersion":' > "$repo/.codeconductor/install-state.json"
both='%F{cyan}MicroSDD v1.3.0 + CodeConductor%f %F{magenta}✳ ♫ △ ➤ ⌘%f'
check_prompt "$both tema %~"

print -r -- '{"harnessVersion":"1.7.0%F{red}"}' > "$repo/.codeconductor/install-state.json"
check_prompt "$both tema %~"

# Un tema puede reescribir el prompt derecho antes de nuestro hook.
RPROMPT='hora %T'
check_prompt "$both hora %T"
cd "$repo/src"
touch .git
check_prompt 'hora %T'
mkdir .codeconductor
touch .codeconductor/config.yml
zstyle ':dotfiles:harness-hud' harness-color green
check_prompt '%F{green}CodeConductor%f hora %T'

cd "$HOME/otro"
check_prompt 'hora %T'
touch .cursorrules
RPROMPT=''
check_prompt '%F{magenta}➤%f'
cd "$HOME"
check_prompt ''
print 'OK · HUD de Zsh'
