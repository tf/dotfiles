_ww() {
  local cur="${COMP_WORDS[COMP_CWORD]}"

  if [[ $COMP_CWORD -eq 1 ]]; then
    COMPREPLY=($(compgen -W "add list remove prune setup claude shell find update-stale retrunk tug push pr" -- "$cur"))
    return
  fi

  if [[ $COMP_CWORD -eq 2 ]]; then
    case "${COMP_WORDS[1]}" in
      remove|rm|setup|claude|c|shell|s|find|f|update-stale|u|retrunk|re|tug|t|push|p|pr)
        COMPREPLY=($(compgen -W "$(_ww_workspace_names)" -- "$cur"))
        ;;
    esac
  fi
}

_ww_workspace_names() {
  local root
  root=$(jj root 2>/dev/null) || return
  local workspaces_dir
  workspaces_dir="$(dirname "$root")/$(basename "$root")-workspaces"

  [[ -d "$workspaces_dir" ]] || return

  local dir
  for dir in "$workspaces_dir"/*/; do
    [[ -d "$dir" ]] && basename "$dir"
  done
}

complete -F _ww ww
