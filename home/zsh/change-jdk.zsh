_CHANGE_JDK_STATE=${XDG_STATE_HOME:-$HOME/.local/state}/change-jdk
_CHANGE_JDK_FLAKE=path:$HOME/.dotfiles/nixDotfiles

_change-jdk-attr-for() {
  if [[ $1 == <-> ]]; then print -r -- "jdk$1"; else print -r -- "$1"; fi
}

_change-jdk-java-home-under() {
  local nested_in_source_build=$1/lib/openjdk
  if [[ -x $nested_in_source_build/bin/java ]]; then
    print -r -- "$nested_in_source_build"
  else
    print -r -- "$1"
  fi
}

_change-jdk-activate() {
  local java_home=$1
  [[ -n $_CHANGE_JDK_BIN ]] && path=(${path:#$_CHANGE_JDK_BIN})
  export JAVA_HOME=$java_home
  path=($java_home/bin $path)
  _CHANGE_JDK_BIN=$java_home/bin
  rehash
}

_change-jdk-deactivate() {
  [[ -n $_CHANGE_JDK_BIN ]] && path=(${path:#$_CHANGE_JDK_BIN})
  unset JAVA_HOME _CHANGE_JDK_BIN
  rehash
}

_change-jdk-realise() {
  local attr=$1 out
  local gcroot=$_CHANGE_JDK_STATE/$attr
  mkdir -p $_CHANGE_JDK_STATE
  out=$(nix build --inputs-from $_CHANGE_JDK_FLAKE \
                  --out-link $gcroot \
                  --print-out-paths "nixpkgs#$attr") || return 1
  local java_home=$(_change-jdk-java-home-under $out)
  if [[ ! -x $java_home/bin/java ]]; then
    print -ru2 -- "change-jdk: nixpkgs#$attr has no bin/java"
    return 1
  fi
  print -r -- "$java_home"
}

_change-jdk-status() {
  print -r -- "JAVA_HOME  ${JAVA_HOME:-(unset, system default)}"
  print -r -- "java       $(java -version 2>&1 | head -1)"
  print -r -- "which      ${$(whence -p java):-not on PATH}"
}

_change-jdk-usage() {
  print -r -- "change-jdk <version>        switch this shell        e.g. change-jdk 25"
  print -r -- "change-jdk default <ver>    switch, and for new shells too"
  print -r -- "change-jdk off              back to the system default"
  print -r -- "change-jdk list             versions nixpkgs has"
  print -r -- "change-jdk status           what is active right now"
}

_change-jdk-list() {
  nix eval --inputs-from $_CHANGE_JDK_FLAKE --raw --apply \
    'p: builtins.concatStringsSep "\n" (builtins.filter (n: builtins.match "(jdk[0-9]+|temurin-bin-[0-9]+|zulu[0-9]+|graalvm-ce)" n != null) (builtins.attrNames p))' \
    'nixpkgs#legacyPackages.x86_64-linux'
  print
}

change-jdk() {
  emulate -L zsh

  case $1 in
    ""|status)
      _change-jdk-status
      print
      _change-jdk-usage
      ;;

    list)
      _change-jdk-list
      ;;

    off|system)
      _change-jdk-deactivate
      rm -f $_CHANGE_JDK_STATE/default
      print -r -- "change-jdk: back to the system default ($(java -version 2>&1 | head -1))"
      ;;

    default)
      if [[ -z $2 ]]; then
        print -ru2 -- "change-jdk: default needs a version, e.g. change-jdk default 21"
        return 1
      fi
      local java_home
      java_home=$(_change-jdk-realise $(_change-jdk-attr-for $2)) || return 1
      _change-jdk-activate $java_home
      mkdir -p $_CHANGE_JDK_STATE
      print -r -- "$java_home" > $_CHANGE_JDK_STATE/default
      print -r -- "change-jdk: $(java -version 2>&1 | head -1) — also the default for new shells"
      ;;

    -h|--help)
      _change-jdk-usage
      ;;

    *)
      local java_home
      java_home=$(_change-jdk-realise $(_change-jdk-attr-for $1)) || return 1
      _change-jdk-activate $java_home
      print -r -- "change-jdk: $(java -version 2>&1 | head -1)"
      ;;
  esac
}

_change-jdk-restore-default() {
  [[ -r $_CHANGE_JDK_STATE/default ]] || return 0
  local java_home=$(<$_CHANGE_JDK_STATE/default)
  [[ -x $java_home/bin/java ]] && _change-jdk-activate $java_home
}

_change-jdk-restore-default
