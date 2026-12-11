#!/usr/bin/env bash
set -eu

. /etc/os-release
case "${ID:-}" in
    cachyos)
        # CachyOS no tiene un glifo propio en Nerd Fonts; mostrar una C distintiva.
        printf '{"text":"C","class":"cachyos","tooltip":"CachyOS"}\n'
        ;;
    arch)
        printf '{"text":"","class":"arch","tooltip":"Arch Linux"}\n'
        ;;
    *)
        if [[ " ${ID_LIKE:-} " == *" arch "* ]]; then
            printf '{"text":"","class":"arch","tooltip":"%s"}\n' "${PRETTY_NAME:-Linux}"
        else
            printf '{"text":"","class":"linux","tooltip":"%s"}\n' "${PRETTY_NAME:-Linux}"
        fi
        ;;
esac
