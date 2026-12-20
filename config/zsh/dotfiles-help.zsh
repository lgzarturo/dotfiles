# ZLE conserva el comando y el cursor mientras la guía ocupa la terminal.
_dotfiles_help_widget() {
  zle -I
  "${${(%):-%x}:A:h:h:h}/bin/dotfiles-help" </dev/tty
  zle reset-prompt
}
zle -N dotfiles-help-widget _dotfiles_help_widget

# CSI u y modifyOtherKeys. En terminales clásicas, usar Ctrl+X seguido de h.
for _dotfiles_keymap in emacs viins vicmd; do
  bindkey -M "$_dotfiles_keymap" $'\e[104;6u' dotfiles-help-widget
  bindkey -M "$_dotfiles_keymap" $'\e[72;6u' dotfiles-help-widget
  bindkey -M "$_dotfiles_keymap" $'\e[27;6;72~' dotfiles-help-widget
  bindkey -M "$_dotfiles_keymap" $'\e[27;6;104~' dotfiles-help-widget
  bindkey -M "$_dotfiles_keymap" '^Xh' dotfiles-help-widget
done
unset _dotfiles_keymap
