# macOS 27 Golden Gate — Dynamic macOS Finder Folder Terminal Title
_goldengate_term_title() {
    local dir="${PWD/#$HOME/~}"
    printf '\033]0;📁 %s — Terminal\007' "$dir"
}
if [[ -n "${BASH_VERSION:-}" ]]; then
    case ";${PROMPT_COMMAND:-};" in
        *";_goldengate_term_title;"*) ;;
        *) PROMPT_COMMAND="_goldengate_term_title${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
    esac
fi
