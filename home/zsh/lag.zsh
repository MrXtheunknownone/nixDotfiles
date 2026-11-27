lag() {
  emulate -L zsh
  setopt local_options

  local -a flags paths
  local arg
  for arg in "$@"; do
    case $arg in
      -*) flags+=("$arg") ;;
      *)  paths+=("$arg") ;;
    esac
  done
  (( $#paths )) || paths=(.)

  local -a listing
  listing=("${(@f)$(command ls -la $flags "${(@)paths}")}") || return

  local line name width=0
  local -A branches
  for line in "${listing[@]}"; do
    [[ $line == total\ * || -z $line || $line == *: ]] && continue
    (( ${#line} > width )) && width=${#line}
    name=$(_lag_name "$line") || continue
    branches[$name]=$(_lag_branch "${paths[1]}/$name")
  done

  for line in "${listing[@]}"; do
    name=$(_lag_name "$line") || { print -r -- "$line"; continue; }
    if [[ -n ${branches[$name]} ]]; then
      printf '%-*s  %s\n' $width "$line" "${branches[$name]}"
    else
      print -r -- "$line"
    fi
  done
}

_lag_name() {
  local -r lsFieldsBeforeTheName=8
  [[ $1 =~ "^([^[:space:]]+[[:space:]]+){$lsFieldsBeforeTheName}" ]] || return 1
  local name=${1:${#MATCH}}
  print -r -- "${name%% -> *}"
}

_lag_branch() {
  [[ -d $1/.git || -f $1/.git ]] || return
  git -C "$1" symbolic-ref --quiet --short HEAD 2>/dev/null \
    || print -r -- "detached ${$(git -C "$1" rev-parse --short HEAD 2>/dev/null)}"
}
