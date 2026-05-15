source <(COMPLETE=bash jj)

_jj_orig_fn=$(complete -p jj 2>/dev/null | grep -oP '(?<=-F )\S+')
eval "$(declare -f "$_jj_orig_fn" | sed '1s/.*/_jj_builtin_complete()/')"
eval "$(complete -p jj | sed "s/$_jj_orig_fn/_jj_custom_complete/")"

_jj_custom_complete() {
    if [[ $COMP_CWORD -eq 2 ]]; then
        case "${COMP_WORDS[1]}" in
            pr|mr|tug)
                local bookmarks
                bookmarks=$(jj bookmark list -T 'name ++ "\n"' --no-pager 2>/dev/null)
                mapfile -t COMPREPLY < <(compgen -W "$bookmarks" -- "${COMP_WORDS[2]}")
                return
                ;;
        esac
    fi

    _jj_builtin_complete "$@"
}

_tuicr_complete() {
    local cur prev
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    if [[ "$prev" == "-r" || "$prev" == "--revisions" ]]; then
        local IFS=$'\013'
        local words=("jj" "log" "-r" "$cur")
        local space=true
        if compopt +o nospace 2>/dev/null; then
            space=false
        fi
        COMPREPLY=( $( \
            _CLAP_IFS="$IFS" \
            _CLAP_COMPLETE_INDEX=3 \
            _CLAP_COMPLETE_COMP_TYPE="$COMP_TYPE" \
            _CLAP_COMPLETE_SPACE="$space" \
            COMPLETE="bash" \
            jj -- "${words[@]}" \
        ) )
        if [[ $? != 0 ]]; then
            unset COMPREPLY
        elif [[ $space == false ]] && [[ "${COMPREPLY-}" =~ [=/:]$ ]]; then
            compopt -o nospace
        fi
    fi
}
complete -o nospace -o bashdefault -o nosort -F _tuicr_complete tuicr
