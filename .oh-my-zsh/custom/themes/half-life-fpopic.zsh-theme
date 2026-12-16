# prompt style and colors based on Steve Losh's Prose theme:
# https://github.com/sjl/oh-my-zsh/blob/master/themes/prose.zsh-theme
#
# vcs_info modifications from Bart Trojanowski's zsh prompt:
# http://www.jukie.net/bart/blog/pimping-out-zsh-prompt
#
# git untracked files modification from Brian Carper:
# https://briancarper.net/blog/570/git-info-in-your-zsh-prompt

#use extended color palette if available
if [[ $TERM = (*256color|*rxvt*) ]]; then
  turquoise="%{${(%):-"%F{81}"}%}"
  orange="%{${(%):-"%F{166}"}%}"
  purple="%{${(%):-"%F{135}"}%}"
  hotpink="%{${(%):-"%F{161}"}%}"
  limegreen="%{${(%):-"%F{118}"}%}"
  k8s_ctx="%{${(%):-"%F{75}"}%}"
  k8s_colon="%{${(%):-"%F{244}"}%}"
  k8s_ns="%{${(%):-"%F{81}"}%}"
else
  turquoise="%{${(%):-"%F{cyan}"}%}"
  orange="%{${(%):-"%F{yellow}"}%}"
  purple="%{${(%):-"%F{magenta}"}%}"
  hotpink="%{${(%):-"%F{red}"}%}"
  limegreen="%{${(%):-"%F{green}"}%}"
  k8s_ctx="%{${(%):-"%F{blue}"}%}"
  k8s_colon="%{${(%):-"%F{white}"}%}"
  k8s_ns="%{${(%):-"%F{cyan}"}%}"
fi

autoload -Uz vcs_info
# enable VCS systems you use
zstyle ':vcs_info:*' enable git svn

# check-for-changes can be really slow.
# you should disable it, if you work with large repositories
zstyle ':vcs_info:*:prompt:*' check-for-changes true

# set formats
# %b - branchname
# %u - unstagedstr (see below)
# %c - stagedstr (see below)
# %a - action (e.g. rebase-i)
# %R - repository path
# %S - path in the repository
PR_RST="%{${reset_color}%}"
FMT_BRANCH=" on ${turquoise}%b%u%c${PR_RST}"
FMT_ACTION=" performing a ${limegreen}%a${PR_RST}"
FMT_UNSTAGED="${orange} ●"
FMT_STAGED="${limegreen} ●"

zstyle ':vcs_info:*:prompt:*' unstagedstr   "${FMT_UNSTAGED}"
zstyle ':vcs_info:*:prompt:*' stagedstr     "${FMT_STAGED}"
zstyle ':vcs_info:*:prompt:*' actionformats "${FMT_BRANCH}${FMT_ACTION}"
zstyle ':vcs_info:*:prompt:*' formats       "${FMT_BRANCH}"
zstyle ':vcs_info:*:prompt:*' nvcsformats   ""


function steeef_chpwd {
  PR_GIT_UPDATE=1
}

function steeef_preexec {
  case "$2" in
  *git*|*svn*) PR_GIT_UPDATE=1 ;;
  esac
}

function steeef_precmd {
  (( PR_GIT_UPDATE )) || return

  # check for untracked files or updated submodules, since vcs_info doesn't
  if [[ -n "$(git ls-files --other --exclude-standard 2>/dev/null)" ]]; then
    PR_GIT_UPDATE=1
    FMT_BRANCH="${PM_RST} on ${turquoise}%b%u%c${hotpink} ●${PR_RST}"
  else
    FMT_BRANCH="${PM_RST} on ${turquoise}%b%u%c${PR_RST}"
  fi
  zstyle ':vcs_info:*:prompt:*' formats       "${FMT_BRANCH}"

  vcs_info 'prompt'
  PR_GIT_UPDATE=
}

# vcs_info running hooks
PR_GIT_UPDATE=1

autoload -U add-zsh-hook
add-zsh-hook chpwd steeef_chpwd
add-zsh-hook precmd steeef_precmd
add-zsh-hook preexec steeef_preexec

# ruby prompt settings
ZSH_THEME_RUBY_PROMPT_PREFIX="with%F{red} "
ZSH_THEME_RUBY_PROMPT_SUFFIX="%{$reset_color%}"
ZSH_THEME_RVM_PROMPT_OPTIONS="v g"

setopt prompt_subst

NEWLINE=$'\n'

zmodload -F zsh/stat b:zstat 2>/dev/null

ZSH_THEME_VIRTUALENV_PREFIX="["
ZSH_THEME_VIRTUALENV_SUFFIX="] "

function _k8s_parse_single_kubeconfig() {
  emulate -L zsh
  setopt extendedglob
  local cfg="$1" line val ctx=""
  local in_contexts=0 item_name="" item_ns=""
  local -A ctx_ns=()

  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%$'\r'}"
    [[ -z "${line//[[:space:]]/}" || "$line" == [[:space:]]#\#* ]] && continue

    # Top-level key (no leading whitespace)
    if [[ "$line" != [[:space:]-]* && "$line" == *:* ]]; then
      if (( in_contexts )) && [[ -n "$item_name" ]]; then
        ctx_ns[$item_name]="$item_ns"
      fi
      in_contexts=0
      item_name=""
      item_ns=""

      if [[ "$line" == current-context:* ]]; then
        val="${line#current-context:}"
        val="${val#"${val%%[![:space:]]*}"}"
        val="${val%"${val##*[![:space:]]}"}"
        val="${${val#\"}%\"}"
        val="${${val#\'}%\'}"
        ctx="$val"
      elif [[ "$line" == contexts:* ]]; then
        in_contexts=1
      fi
      continue
    fi

    (( in_contexts )) || continue

    # New item in `contexts:` list (`- context:` or `- name: ...`)
    if [[ "$line" == [[:space:]]#-[[:space:]]* || "$line" == [[:space:]]#- ]]; then
      if [[ -n "$item_name" ]]; then
        ctx_ns[$item_name]="$item_ns"
      fi
      item_name=""
      item_ns=""
      if [[ "$line" == [[:space:]]#-[[:space:]]##name:* ]]; then
        val="${line#*name:}"
        val="${val#"${val%%[![:space:]]*}"}"
        val="${val%"${val##*[![:space:]]}"}"
        val="${${val#\"}%\"}"
        val="${${val#\'}%\'}"
        item_name="$val"
      fi
      continue
    fi

    if [[ "$line" == (#b)[[:space:]]##name:[[:space:]]#(*) ]]; then
      # Context entry's `name:` sits at indent <= 4 (avoid matching nested extension names)
      local indent="${line%%name:*}"
      if (( ${#indent} <= 4 )); then
        val="${match[1]}"
        val="${val%"${val##*[![:space:]]}"}"
        val="${${val#\"}%\"}"
        val="${${val#\'}%\'}"
        item_name="$val"
      fi
    elif [[ "$line" == (#b)[[:space:]]##namespace:[[:space:]]#(*) ]]; then
      val="${match[1]}"
      val="${val%"${val##*[![:space:]]}"}"
      val="${${val#\"}%\"}"
      val="${${val#\'}%\'}"
      item_ns="$val"
    fi
  done < "$cfg"

  if (( in_contexts )) && [[ -n "$item_name" ]]; then
    ctx_ns[$item_name]="$item_ns"
  fi

  [[ -z "$ctx" ]] && return 1
  local ns="${ctx_ns[$ctx]}"
  REPLY="${ctx} ${ns:-default}"
}

typeset -g _K8S_PROMPT_CACHE_KEY=""
typeset -g _K8S_PROMPT_CACHE_VAL=""

function k8s_prompt_info() {
  (( $+commands[kubectl] )) || return
  local kubeconfig="${KUBECONFIG:-$HOME/.kube/config}"
  local -a cfg_files=("${(@s/:/)kubeconfig}")
  local f mtime cache_key="" existing=0

  for f in "${cfg_files[@]}"; do
    [[ -n "$f" && -f "$f" ]] || continue
    existing=1
    mtime=$(zstat +mtime "$f" 2>/dev/null) || mtime=0
    cache_key+="${f}:${mtime};"
  done
  (( existing )) || return

  if [[ "$cache_key" != "$_K8S_PROMPT_CACHE_KEY" ]]; then
    local k8s_info="" REPLY=""
    if (( ${#cfg_files} == 1 )) && [[ -r "${cfg_files[1]}" ]]; then
      _k8s_parse_single_kubeconfig "${cfg_files[1]}" && k8s_info="$REPLY"
    else
      k8s_info=$(kubectl config view --minify --output 'jsonpath={.current-context}{" "}{..namespace}' 2>/dev/null)
    fi

    if [[ -z "$k8s_info" ]]; then
      _K8S_PROMPT_CACHE_VAL=""
    else
      local ctx="${k8s_info%% *}"
      local ns="${k8s_info#* }"
      [[ "$ctx" == "$ns" || -z "$ns" ]] && ns="default"
      _K8S_PROMPT_CACHE_VAL="${ZSH_THEME_K8S_PROMPT_PREFIX=(}${k8s_ctx}${ctx}${k8s_colon}:${k8s_ns}${ns}${PR_RST}${ZSH_THEME_K8S_PROMPT_SUFFIX=)} "
    fi
    _K8S_PROMPT_CACHE_KEY="$cache_key"
  fi

  [[ -n "$_K8S_PROMPT_CACHE_VAL" ]] && echo -n "$_K8S_PROMPT_CACHE_VAL"
}

PROMPT="%{$fg[green]%}\$(virtualenv_prompt_info)%{$reset_color%}\$(k8s_prompt_info)%{$reset_color%}"
PROMPT+="${purple}%n%{$reset_color%} in ${limegreen}%~%{$reset_color%}\$(ruby_prompt_info)\$vcs_info_msg_0_ ${orange}${NEWLINE}\$%{$reset_color%} "
