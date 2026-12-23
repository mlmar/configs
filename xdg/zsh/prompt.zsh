autoload -Uz vcs_info add-zsh-hook

# Keep the leading space with the branch so it disappears outside Git.
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' (%b)'

add-zsh-hook precmd vcs_info

setopt PROMPT_SUBST
PROMPT='%n@%m %1~${vcs_info_msg_0_} %# '
