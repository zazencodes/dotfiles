if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Shell config
export LANG=en_US.UTF-8

# Alacritty config
# https://chatgpt.com/c/a7b8eecc-e9d4-490d-9379-583c954945e3
bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word
# Ghostty in tmux currently sends Alt+Right/Left as Esc-f / Esc-b
bindkey '^[f' forward-word
bindkey '^[b' backward-word
bindkey -M viins '^[f' forward-word
bindkey -M viins '^[b' backward-word

# Extend PATH
export PATH="$PATH:/opt/homebrew/bin:$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin"
export PATH="$PATH":"$HOME/.pub-cache/bin"
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH" # postgres version 16
export PATH="/Users/alex/.antigravity/antigravity/bin:$PATH"
export PATH=/Users/alex/.opencode/bin:$PATH
# Homebrew openjdk (keg-only) ahead of the /usr/bin/java wrapper, which would
# otherwise resolve to openjdk@17. Firebase emulators need JDK 21+.
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
export JAVA_HOME="/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home"
# export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

# Load credentials
[[ -f $HOME/.secrets/global.sh ]] && source $HOME/.secrets/global.sh

# On-demand secrets
alias load-openai='export OPENAI_API_KEY="$(cat ~/.secrets/openai)"'
alias clear-openai='unset OPENAI_API_KEY'

alias load-anthropic='export ANTHROPIC_API_KEY="$(cat ~/.secrets/anthropic)"'
alias clear-anthropic='unset ANTHROPIC_API_KEY'

alias load-gemini='export GEMINI_API_KEY="$(cat ~/.secrets/gemini)"'
alias clear-gemini='unset GEMINI_API_KEY'

alias load-opencode='export OPENCODE_API_KEY="$(cat ~/.secrets/opencode)"'
alias clear-opencode='unset OPENCODE_API_KEY'

alias load-serpapi='export SERPAPI_KEY="$(cat ~/.secrets/serpapi)"'
alias clear-serpapi='unset SERPAPI_KEY'

alias load-ninerouter='export NINEROUTER_API_KEY="$(cat ~/.secrets/9router)"'
alias clear-ninerouter='unset NINEROUTER_API_KEY'

alias load-typesafe='export TYPESAFE_API_KEY="$(cat ~/.secrets/typesafe)"'
alias clear-typesafe='unset TYPESAFE_API_KEY'

# Scoped secret runner
with-secrets() {
  local -a env_pairs
  local var file candidate

  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "--" ]]; then
      shift
      break
    fi

    var="$1"
    file=""
    # Look for matching file in ~/.secrets:
    # 1. Exact match (e.g. ~/.secrets/OPENCODE_API_KEY)
    # 2. Lowercase match (e.g. ~/.secrets/opencode_api_key)
    # 3. Stripped _API_KEY (e.g. OPENCODE_API_KEY -> ~/.secrets/opencode)
    # 4. Stripped _KEY (e.g. OPENCODE_KEY -> ~/.secrets/opencode)
    for candidate in "$var" "${(L)var}" "${(L)${var%_API_KEY}}" "${(L)${var%_KEY}}"; do
      if [[ -f "$HOME/.secrets/$candidate" ]]; then
        file="$HOME/.secrets/$candidate"
        break
      fi
    done

    if [[ -n "$file" ]]; then
      env_pairs+=("$var=$(cat "$file")")
    else
      echo "Error: No secret file found for '$var' in ~/.secrets" >&2
      return 1
    fi
    shift
  done

  if [[ ${#env_pairs[@]} -eq 0 || $# -eq 0 ]]; then
    echo "Usage: with-secrets VAR1 [VAR2...] -- command [args...]" >&2
    return 1
  fi

  env "${env_pairs[@]}" "$@"
}


# AI cli shortcuts
alias pi='with-secrets OPENCODE_API_KEY NINEROUTER_API_KEY -- pi'
alias aicmd='with-secrets OPENAI_API_KEY -- aicmd'
alias aiq='npx -y quota-axi --tui --allow-keychain-prompt'

# Neovim
alias vim=nvim
export VISUAL=nvim
export EDITOR="$VISUAL"

# fzf (Overrides and ctrl+r ctrl+t [cd with fuzzy search])
# Need to install fd for commands below to work
source <(fzf --zsh)
export FZF_CTRL_T_OPTS="--height 40% --no-scrollbar"
export FZF_CTRL_T_COMMAND='fd --hidden --follow --exclude .git'
export FZF_CTRL_R_OPTS="--height=40% --reverse --no-scrollbar"

# Map Command+R (emitted by Alacritty as custom sequence) to classic history search
# This is for situations where you don't want to reveal terminal history (screen sharing)
# - Press Cmd+R repeatedly to keep searching BACKWARDS
# - Press Cmd+S repeatedly to keep searching FORWARDS (find newer queries if you went too far)
bindkey '\e[CmdR~' history-incremental-search-backward
bindkey '\e[CmdS~' history-incremental-search-forward

# cd widgets
_fzf_cd_widget_local() {
  local FZF_ALT_C_COMMAND='fd --type d --max-depth 1 --hidden --follow --exclude .git .'
  zle fzf-cd-widget
}
zle -N _fzf_cd_widget_local

_fzf_cd_widget_recursive() {
  local FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git . | awk -F'/' '{print NF-1, \$0}' | sort -n | cut -d' ' -f2-"
  zle fzf-cd-widget
}
zle -N _fzf_cd_widget_recursive

# Use Ctrl+G for local cwd directories and Ctrl+F for recursive directory search
bindkey '^E' _fzf_cd_widget_local
bindkey '^G' _fzf_cd_widget_recursive

# **<tab> using fd, ignore git and sort folders by depth (will fail for really large dirs, e.g. ~/)
_fzf_compgen_dir() {
  fd --type d --hidden --follow --exclude ".git" . "$1" | awk -F'/' '{print NF-1, $0}' | sort -n | cut -d' ' -f2-
}


# eza
export EZA_COLORS="ur=0:uw=0:ux=0:ue=0:gr=0:gw=0:gx=0:tr=0:tw=0:tx=0:su=0:sf=0:oc=0:xa=0:uu=0:uR=0:un=0:gu=0:gR=0:gn=0:lc=0:lm=0:sn=0:nb=0:nk=0:nm=0:ng=0:nt=0"

# ls: eza styling, standard ls flags (-l -a -A -r -t -S -R -d -F -1 -h)
function ls {
  local -a eza_args=(--icons=always) paths=()
  local sort="" reverse=0 long=0 flag
  for arg in "$@"; do
    case $arg in
      --*) eza_args+=("$arg") ;;
      -?*)
        for flag in ${(s::)arg#-}; do
          case $flag in
            l) long=1 ;;
            a) eza_args+=(-aa) ;;
            A) eza_args+=(-a) ;;
            R|d|F|1) eza_args+=("-$flag") ;;
            r) reverse=1 ;;
            t) sort=modified ;;
            S) sort=size ;;
            h) ;;
            *) print -u2 "ls: unsupported flag -$flag"; return 1 ;;
          esac
        done ;;
      *) paths+=("$arg") ;;
    esac
  done
  (( long )) && eza_args+=(-l) || eza_args+=(-1)
  # ls sorts -t newest first and -S largest first; eza sorts both ascending
  if [[ -n $sort ]]; then
    eza_args+=(--sort="$sort")
    (( reverse )) || eza_args+=(-r)
  else
    (( reverse )) && eza_args+=(-r)
  fi
  eza "${eza_args[@]}" "${paths[@]}"
}
alias lr="eza --long --icons=always --sort=newest"
alias lt="eza -1 --icons=always -T"
alias ltt="eza -1 --icons=always -T -L=2"
alias lttt="eza -1 --icons=always -T -L=3"

# Tmux
alias t=tmux
# Alt-d (ESC d) delete forward word
bindkey -M viins '^[d' kill-word


# Python
# Use symlinks instead of aliases, for proper virtual env activation support
# >>> ln -vs /opt/homebrew/bin/python3.12 ~/bin/python
# >>> ln -vs /opt/homebrew/bin/pip3.12 ~/bin/pip
# alias python3.12=/opt/homebrew/bin/python3.12
# alias pip3.12=/opt/homebrew/bin/pip3.12
# alias python=/opt/homebrew/bin/python3.12
# alias pip=/opt/homebrew/bin/pip3.12
alias python3=/opt/homebrew/bin/python3.12
alias pip3=/opt/homebrew/bin/pip3.12
alias pyv=$HOME/virtualenvs/adhoc/bin/python
alias piv=$HOME/virtualenvs/adhoc/bin/pip
alias jn='$HOME/virtualenvs/adhoc/bin/jupyter notebook'
alias jc='$HOME/virtualenvs/adhoc/bin/jupyter console'
export JUPYTER_NOTEBOOK_STYLE='from IPython.display import HTML;HTML("<style>div.text_cell_render{font-size:130%;padding-top:50px;padding-bottom:50px}</style>")'

# Git
alias gits='git status'
alias gita='git add -u'
gitm() { git commit -m "$1" }
alias gitp='git push'
alias gitu='git commit -m "Update $(date +%F)"'
alias gitq='git add -u && git commit -m "Update $(date +%F)" && git push'

# Plain text (using Neovim configured above via $VISUAL)
# export EDITOR='mate -w'
nn() { touch ~/Downloads/$1 && mate $1 }

# Path shortcuts
alias zz='cd $HOME/pro/zazencodes-automations'
dots() {
  if [[ -z "$TMUX" ]]; then
    echo "Error: dots must be run inside tmux." >&2
    return 1
  fi

  cd "$HOME/dotfiles" || return 1
  tmux split-window -hbd -c "$HOME/dotfiles" agy
  nvim
}

# Obsidian vaults: AzathHouse (personal), StarvaldDemelain (business)
alias oo='cd $HOME/obsidian/StarvaldDemelain'
alias oa='cd $HOME/obsidian/AzathHouse'
alias oc='cd $HOME/obsidian/Consulting'
alias op='cd $HOME/pro'
alias o-cheat='cd "$HOME/obsidian/AzathHouse/Areas/SWE/Cheat Sheets"'
alias o-canvas='cd $HOME/obsidian/ZazenCodesCanvas'

# Private aliases: ~/dotfiles/.zshrc.private is gitignored and exists only on
# this machine. Put anything that names clients or private projects there. It
# is not in the repo, so it does not carry over to a new machine.
[[ -f $HOME/dotfiles/.zshrc.private ]] && source $HOME/dotfiles/.zshrc.private

# ------------------------------------------------------------------------------
# HISTORICAL CONTEXT:
# The aliases below were part of the 2024 ZazenCodes Obsidian Zettelkasten &
# Notion synchronization workflow featured on the ZazenCodes YouTube channel.
# Disabled in 2026: The ZazenCodes vault was migrated to AzathHouse, and note
# organization is now managed directly with coding agents.
# ------------------------------------------------------------------------------
# alias or='vim $HOME/obsidian/ZazenCodes/inbox/*.md'
# alias ou='cd $HOME/pro/notion-obsidian-sync-zazencodes && node batchUpload.js --lastmod-days-window 5'
# alias cd_obsidian_cloud="cd '/Users/alex/Library/Mobile Documents/iCloud~md~obsidian/Documents'"
# alias cd_zazencodes_canvas="cd ~/obsidian/ZazenCodesCanvas"

# Media shortcuts
alias relink_content='cd "/Volumes/T7 Shield/reLink . 1 . Content"'

# App aliases
alias cat='bat -pp'
alias icat='kitty icat'
alias p='pbcopy'
# alias vue='$HOME/.yarn/bin/vue'
# alias httpx='$HOME/go/bin/httpx'
# alias sqlj='java -jar /Applications/SQLWorkbenchJ.app/Contents/Java/sqlworkbench.jar </dev/null &>/dev/null &'

# App shortcuts
alias lg=lazygit
# alias leet="nvim leetcode.nvim"

# Ollama
alias llm_gs="llm -m gemma3:4b "
alias llm_gm="llm -m gemma3:12b "
alias llm_gl="llm -m gemma3:27b "
alias llm="with-secrets OPENAI_API_KEY -- llm"

# Local LLM tools
alias llm_cat_dir="find . -maxdepth 1 -type f | xargs -I {} sh -c 'echo \"\n=== {} ===\n\"; cat {}'"
# alias zc2git="mcphost --system-prompt ~/pro/zazencodes-season-2/src/mcphub/zc_season_2_git.json -m anthropic:claude-sonnet-4-0"
# alias fgemini="export GEMINI_MODEL='gemini-2.5-flash' && gemini"
alias a="aichat -e"
# uncomment for youtube
# alias claude='CLAUDE_CONFIG_DIR="$HOME/.claude-zazencodes" claude  --dangerously-skip-permissions'
alias claude='claude  --dangerously-skip-permissions'

# Dir list, nav
alias cl="clear"
alias z="cd"
# alias lr="ls -lrt"
# alias zr="cd $(ls -td -- $(pwd)/*/ | head -n 1)"
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias ......="cd ../../../../.."

# cd to latest dir
zr() {
  # (*(/om[1]) → *    : all names
  #              /    : only directories
  #              o    : order by oldest first
  #              m    : use modification time
  #              [1]  : pick the 1st (i.e. newest) )
  local target
  target=(*(/om[1]))

  if [[ -d $target ]]; then
    cd -- "$target"
  else
    echo "cdr: no subdirectories found" >&2
    return 1
  fi
}


# Colors
# alias ls="ls -G"

# Zsh
ZSH_THEME="powerlevel10k/powerlevel10k"

# Only use p10k (terminal runs much faster than with full oh-my-zsh setup)
# I just put it in the ~/.oh-my-zsh folder for legacy reasons
# Install: git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
source ~/.oh-my-zsh/custom/themes/powerlevel10k/powerlevel10k.zsh-theme

# Installed with brew
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_HIGHLIGHT_STYLES[alias]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[command]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=green,bold'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=green,bold'

# This file (below) is generated when running p10k config for the first time
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/alex/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/alex/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/alex/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/alex/google-cloud-sdk/completion.zsh.inc'; fi

# Added by Windsurf
# export PATH="/Users/alex/.codeium/windsurf/bin:$PATH"

# Utilities
alias genpass='openssl rand -base64 24 | tr -dc "[:alnum:][:punct:]" | fold -w 24 | head -n 1' # generate random 24-char password
alias vims='nvim ~/Downloads/scratch.md' # open a scratchpad in vim

# Added by Antigravity
export PATH="/Users/alex/.antigravity/antigravity/bin:$PATH"

# kimi-code
export PATH="/Users/alex/.kimi-code/bin:$PATH"


# Added by Antigravity CLI installer
export PATH="/Users/alex/.local/bin:$PATH"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<
