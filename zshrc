#region functions
function command_exists {
  type "$1" >/dev/null 2>&1
}

#endregion

#region homebrew provided stuff: zsh completions, libs
if command_exists brew; then
  brew_prefix="$(brew --prefix)"

  FPATH="$brew_prefix/share/zsh/site-functions:$FPATH"

  export PATH="$brew_prefix/opt/libpq/bin:$PATH"

  if [ -f "$brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    source "$brew_prefix/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  fi
fi

FPATH="$HOME/.dotfiles/completions:$FPATH"
#endregion

#region shell setup with sourcing and evals

source ~/.profile

# Source Prezto.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# agents have no TTY to answer overwrite guards; zpreztorc drops safe-ops too
if [ -n "${CLAUDECODE:-}${AIDER:-}" ]; then
  setopt clobber
fi


# repo-mark: one color, glyph, and name per repo, shared by the prompt, the
# Ghostty tab, and Claude's status line and hooks; refreshed on cd
if command_exists repo-mark; then
  _repo_mark_chpwd() { read -r REPO_COLOR REPO_GLYPH REPO_NAME <<< "$(repo-mark)"; }
  autoload -Uz add-zsh-hook
  add-zsh-hook chpwd _repo_mark_chpwd
  _repo_mark_chpwd
fi

# Ghostty tab titles: repo-mark glyph and repo name (or last two dirs) at the
# prompt, plus the command while it runs; ghostty's own title feature is off
# (no-title). Titles can't be colored, so the cursor carries the repo color.
if [[ "${TERM_PROGRAM:-}" == ghostty ]]; then
  # claude-attention rewrites this title while Claude waits; keep them alike
  _tab_title_base() {
    if [[ -n ${REPO_NAME:-} ]]; then
      print -r -- "$REPO_GLYPH $REPO_NAME"
    else
      print -rP -- '%2~'
    fi
  }
  _tab_title_precmd() {
    print -rn -- $'\e]0;'"$(_tab_title_base)"$'\a'
    # OSC 12 cursor color, re-sent each prompt in case a program changed it
    [[ -n ${REPO_COLOR:-} ]] && print -rn -- $'\e]12;'"$REPO_COLOR"$'\a'
  }
  _tab_title_preexec() {
    # array, so a one-word command isn't indexed as a string ("claude" -> "c")
    local -a words=(${(z)1})
    print -rn -- $'\e]0;'"$(_tab_title_base) › ${words[1]:t}"$'\a'
  }
  # OSC 112 hands the cursor color back to the theme when the shell exits
  _cursor_color_reset() { print -rn -- $'\e]112\a'; }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _tab_title_precmd
  add-zsh-hook preexec _tab_title_preexec
  add-zsh-hook zshexit _cursor_color_reset
fi

# setup starship
if command_exists starship; then
  eval "$(starship init zsh)"

  # repo-mark before the prompt; zsh owns the blank line between prompts
  # (starship add_newline is off) because starship's own newline would land
  # before the mark
  if [[ -n ${REPO_GLYPH:-} ]]; then
    _prompt_gap_precmd() { (( ${+_prompt_drawn} )) && _prompt_gap=$'\n'; _prompt_drawn=1; }
    PROMPT='${_prompt_gap}%F{${REPO_COLOR}}${REPO_GLYPH}%f '"$PROMPT"
    # no gap on the first prompt, so a fresh shell starts at the top
    add-zsh-hook precmd _prompt_gap_precmd
  fi
fi

# setup fzf
if command_exists fzf; then
  # colors follow the Ghostty neon-ember theme; #ff8800 is its accent
  export FZF_DEFAULT_OPTS="--color=fg:-1,bg:-1,hl:#ff8800,fg+:15,bg+:0,hl+:#ff8800,info:8,prompt:#ff8800,pointer:#ff8800,marker:2,spinner:#ff8800,header:8,border:8,gutter:-1"
  eval "$(fzf --zsh)"
fi

# setup zoxide — smart cd only in interactive TTYs; agents keep builtin cd
if command_exists zoxide; then
  _zoxide_use_cd_shim() {
    [ -n "${CLAUDECODE:-}${AIDER:-}" ] && return 1
    case $- in *i*) ;; *) return 1 ;; esac
    [ -t 1 ] || return 1
    return 0
  }

  if _zoxide_use_cd_shim; then
    eval "$(zoxide init --cmd cd zsh)"
  else
    eval "$(zoxide init zsh)"
  fi
  unset -f _zoxide_use_cd_shim
fi

#region completion optimizations
# Minimal completion setup
mkdir -p ~/.zsh/cache
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache
# zstyle ':completion:*' menu select
# zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# setup carapace
if command_exists carapace; then
  export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense' # optional
  zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
  source <(carapace _carapace)
fi
#endregion


# Fuzzy brew functions
brew-remove() {
  brew list --formula | fzf --multi --reverse --prompt="remove> " | xargs -r brew uninstall
}

#endregion

# source ~/.zshrc.local
if [ -f "$HOME/.zshrc.local" ]; then
  source "$HOME/.zshrc.local"
fi

#endregion

#region aliases

#region# git related (some found in @holman's dotfiles)
glog() {
  git log --abbrev-commit --date=short --decorate=short --decorate-refs='refs/heads/*' --decorate-refs='refs/tags/*' --pretty=format:'%C(red)%h%Creset %C(bold blue)%an%Creset: %s %C(yellow)%d%Creset %C(green)(%ad)%Creset'
}

alias gcp='git cherry-pick -x'
alias gd='git diff'
alias gs='tig status -sb'
alias gundo="git reset --soft HEAD~1"

lag() {
  lazygit --use-config-file ~/.config/lazygit/config.yml -p "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" "$@"
}

# git_default_branch: get the default branch of the current git repository (assumes remote is named 'origin')
function git_default_branch() {
  git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@'
}

gnew() {
  local new_branch="$1"
  local default_branch stash_name had_stash=0

  if [ -z "$new_branch" ]; then
    echo "usage: gnew <branch-name>" >&2
    return 1
  fi

  default_branch="$(git_default_branch)" || return 1
  stash_name="gnew: $(date +%Y-%m-%dT%H:%M:%S)"

  if ! git diff --quiet || ! git diff --cached --quiet || [ -n "$(git ls-files --others --exclude-standard)" ]; then
    git stash push -u -m "$stash_name" || return 1
    had_stash=1
  fi

  git fetch --all --prune || return 1

  if git show-ref --verify --quiet "refs/heads/$new_branch"; then
    git switch "$new_branch" || return 1
  else
    git switch -c "$new_branch" "origin/$default_branch" || return 1
  fi

  if [ "$had_stash" -eq 1 ]; then
    if git stash apply "stash^{/$stash_name}"; then
      git stash drop "stash^{/$stash_name}" >/dev/null
    else
      echo "stash kept due to conflicts: $stash_name" >&2
      return 1
    fi
  fi
}

# git_changed: show files changed in the current branch, compared to the default branch
function git_changed() {
  local branch=${1:-$(git_default_branch)}
  git diff --name-only --diff-filter=AM "$branch...HEAD"
}

alias git-changed="git_changed"
alias git-staged="git diff --name-only --cached"

#endregion

#region# ruby & rails, node aliases

function rubocop_update() {
  bundle update $(rg -o "rubocop[\w-]*" Gemfile | tr '\n' ' ')
}

alias be='bundle exec'
alias ber='RAILS_ENV=${RAILS_ENV:-test} bundle exec rspec'
alias rr='bundle exec rails routes | fzf'
alias rubocop-update="rubocop_update"
#endregion

#region# grepping code
alias ag="rg"
#endregion

#region# pleasent path traversal
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
#endregion

#region# magic folder commands
alias pg="playground"
#endregion

#region# better cat
if command_exists bat; then
  # use bat for cat, and let it behave like cat
  alias cat="bat --style=plain --paging=never"
fi

#endregion

#region# likewise powerful aliases beginning with 'l'
alias less="less -R"

if command_exists lsd; then
  alias ls='lsd'
  alias ll='lsd -la'
  alias la='lsd -a'
fi

if command_exists lazydocker; then
  alias lad="lazydocker"
fi

#endregion

#region# powerful aliases beginning with 'p'
alias p8="ping 8.8.8.8"
#endregion

#endregion

#region sweetened history
# Some settings taken from various sources to enhance Zsh history:
# - https://www.soberkoder.com/better-zsh-history/
# - https://github.com/oleander/dotfiles
# - https://hassek.github.io/zsh-history-tweaking/
# Thanks! <3
setopt HIST_VERIFY            # Allow editing before executing commands retrieved from history.
setopt SHARE_HISTORY          # Share history between sessions.
setopt EXTENDED_HISTORY       # Write history in ":start:elapsed;command" format.
setopt HIST_FIND_NO_DUPS      # Prevent duplicate matching entries.
setopt INC_APPEND_HISTORY     # Immediately append to history file.
setopt HIST_EXPIRE_DUPS_FIRST # Expire duplicated entries first.
setopt HIST_IGNORE_DUPS       # Ignore consecutive duplicate entries.
setopt HIST_IGNORE_ALL_DUPS   # Delete old entry if a duplicate is recorded.
setopt HIST_IGNORE_SPACE      # Exclude entries that start with a space.
setopt HIST_SAVE_NO_DUPS      # Do not save duplicate entries.
setopt HIST_REDUCE_BLANKS     # Remove extra blanks.

export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=1000000000
export SAVEHIST=1000000000

alias hgrep="history 0 | grep"
#endregion

#region key bindings

# jumping words with Alt and left/right arrow
bindkey "^[^[[C" forward-word
bindkey "^[^[[D" backward-word
#endregion

