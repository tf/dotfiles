source <(COMPLETE=bash jj)

_jj_orig_fn=$(complete -p jj 2>/dev/null | grep -oP '(?<=-F )\S+')
eval "$(declare -f "$_jj_orig_fn" | sed '1s/.*/_jj_builtin_complete()/')"
eval "$(complete -p jj | sed "s/$_jj_orig_fn/_jj_custom_complete/")"

_jj_custom_complete() {
    if [[ $COMP_CWORD -eq 2 ]]; then
        case "${COMP_WORDS[1]}" in
            pr|tug)
                local bookmarks
                bookmarks=$(jj bookmark list -T 'name ++ "\n"' --no-pager 2>/dev/null)
                mapfile -t COMPREPLY < <(compgen -W "$bookmarks" -- "${COMP_WORDS[2]}")
                return
                ;;
        esac
    fi

    _jj_builtin_complete "$@"
}
