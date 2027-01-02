#!/usr/bin/env bash
# Installs the FX Stack skills for Claude Code, Codex and OpenCode.
#
#   ./install.sh                 copy every skill
#   ./install.sh fxreview fxtest copy only these
#   ./install.sh --link          symlink instead of copy (to edit the skills from this repo)
#   ./install.sh --force         also replace folders this script didn't install
#   ./install.sh --uninstall     remove the skills this script installed
#
# Destinations: ~/.claude/skills (Claude Code), ~/.agents/skills (Codex and other
# agents) and ~/.config/opencode/skills (OpenCode). FX_STACK_DESTS overrides them
# (colon-separated list of folders).
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
PREFIX=fx # in a fork, your own: with PREFIX=ab, fxtest is installed as abtest
MARKER=".fx-stack"
MODE=copy
FORCE=0
UNINSTALL=0
NAMES=()

for arg in "$@"; do
    case "$arg" in
        --link) MODE=link ;;
        --force) FORCE=1 ;;
        --uninstall) UNINSTALL=1 ;;
        -h|--help) sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        -*) echo "Unknown option: $arg" >&2; exit 1 ;;
        *) NAMES+=("$arg") ;;
    esac
done

case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
        if [ "$MODE" = link ]; then echo "On Windows use install.ps1 -Link (ln -s copies here)" >&2; exit 1; fi ;;
esac

if [ "$MODE" = link ] && [ "$PREFIX" != fx ]; then
    echo "--link can't rename the skills: install a copy, or go back to PREFIX=fx" >&2
    exit 1
fi

if [ -n "${FX_STACK_DESTS:-}" ]; then
    IFS=':' read -r -a DESTS <<< "$FX_STACK_DESTS"
else
    DESTS=(
        "$HOME/.claude/skills"
        "$HOME/.agents/skills"
        "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills"
    )
fi

if [ ${#NAMES[@]} -eq 0 ]; then
    for d in "$SRC"/*/; do
        [ -f "$d/SKILL.md" ] && NAMES+=("$(basename "$d")")
    done
fi

for name in "${NAMES[@]}"; do
    if [ ! -f "$SRC/$name/SKILL.md" ]; then
        echo "Unknown skill: $name" >&2
        exit 1
    fi
done

# Ours = a symlink into this repo, or a copied folder with the marker file.
is_ours() {
    local target="$1" name="$2"
    if [ -L "$target" ]; then
        [ "$(readlink "$target")" = "$SRC/$name" ]
    else
        [ -f "$target/$MARKER" ]
    fi
}

# With another prefix, renames every skill this repo has wherever a copied text mentions it.
SUFFIXES="$(for d in "$SRC"/fx*/; do basename "$d"; done | sed 's/^fx//' | paste -sd '|' -)"
rename_mentions() {
    find "$1" -type f -name '*.md' | while IFS= read -r file; do
        sed -E -e ':a' -e "s/(^|[^[:alnum:]_-])fx($SUFFIXES)([^[:alnum:]_-]|$)/\1$PREFIX\2\3/" -e 'ta' "$file" > "$file.tmp"
        mv "$file.tmp" "$file"
    done
}

for dest in "${DESTS[@]}"; do
    mkdir -p "$dest"
    for name in "${NAMES[@]}"; do
        target="$dest/${name/#fx/$PREFIX}"

        if [ "$UNINSTALL" = 1 ]; then
            if [ -L "$target" ] || [ -e "$target" ]; then
                if is_ours "$target" "$name"; then
                    if [ -L "$target" ]; then rm "$target"; else rm -rf "$target"; fi
                    echo "Removed $target"
                else
                    echo "Skipped $target: not installed by FX Stack"
                fi
            fi
            continue
        fi

        if [ -L "$target" ]; then
            rm "$target" # only the link, never what it points to
        elif [ -e "$target" ]; then
            if is_ours "$target" "$name" || [ "$FORCE" = 1 ]; then
                rm -rf "$target"
            else
                echo "Skipped $target: a folder FX Stack didn't install (use --force to replace it)"
                continue
            fi
        fi

        if [ "$MODE" = link ]; then
            ln -s "$SRC/$name" "$target"
            echo "Linked $name -> $target"
        else
            cp -R "$SRC/$name" "$target"
            if [ "$PREFIX" != fx ]; then rename_mentions "$target"; fi
            echo "fx-stack" > "$target/$MARKER"
            echo "Copied $name -> $target"
        fi
    done
done

if [ "$UNINSTALL" = 1 ]; then echo "FX Stack skills removed"; else echo "FX Stack skills installed (${#NAMES[@]})"; fi
