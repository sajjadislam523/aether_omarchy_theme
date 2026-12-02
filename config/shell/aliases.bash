# AETHER aliases — sourced by aether-post.bash in every interactive bash.
#
# A name that is already an alias or function (Omarchy's ls/lt/g/gcm/..,
# or one of yours) is left alone: AETHER only fills gaps. Your synced
# aliases (user-aliases.bash) load after this file and win.

_aether_alias() {
  local name="$1" value="$2"
  [[ $(type -t "$name") == alias || $(type -t "$name") == function ]] && return
  alias "$name=$value"
}

# ---------------------------------------------------------------- AETHER
# The `aether` command lives in ~/.local/bin (linked by install.sh); fall back
# to the repo copy so the aliases work even before that link exists.
command -v aether >/dev/null 2>&1 || _aether_alias aether "\"$AETHER_DIR/bin/aether\""
_aether_alias aether-update 'aether update'
_aether_alias aether-restart 'aether restart'
_aether_alias aether-lock-preview 'aether lock-preview'
_aether_alias aether-log 'aether log'
_aether_alias aether-doctor 'aether doctor'
_aether_alias aether-aliases 'aether aliases'

# -------------------------------------------------------------- listings
# Omarchy already makes ls/lsa/lt/lta eza listings.
if command -v eza >/dev/null 2>&1; then
  _aether_alias ll 'eza -lah --group-directories-first --icons=auto --git'
  _aether_alias la 'eza -a --group-directories-first --icons=auto'
  _aether_alias l 'eza --group-directories-first --icons=auto'
fi
if command -v bat >/dev/null 2>&1; then
  _aether_alias cat 'bat --paging=never --style=plain'
fi

# ------------------------------------------------------------------- git
# Omarchy has g, gcm, gcam, gcad.
_aether_alias gs 'git status -sb'
_aether_alias ga 'git add'
_aether_alias gd 'git diff'
_aether_alias gds 'git diff --staged'
_aether_alias gl 'git log --oneline --graph --decorate -20'
_aether_alias gp 'git push'
_aether_alias gpl 'git pull --ff-only'
_aether_alias gco 'git checkout'
_aether_alias gb 'git branch'

# ------------------------------------------------------------- everyday
_aether_alias grep 'grep --color=auto'
_aether_alias ip 'ip -color=auto'
_aether_alias df 'df -h'
_aether_alias du 'du -h'
_aether_alias free 'free -h'
_aether_alias ports 'ss -tulpn'
_aether_alias cls 'clear'
_aether_alias reload 'exec bash'
_aether_alias update 'omarchy update'

if [[ $(type -t mkcd) != function && $(type -t mkcd) != alias ]]; then
  mkcd() { mkdir -p -- "$1" && builtin cd -- "$1"; }
fi

unset -f _aether_alias
