#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
    printf 'Usage: %s /path/to/project-root\n' "$0" >&2
    exit 2
fi

skill_repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
project_dir=$(CDPATH= cd -- "$1" && pwd -P)
skill_name=layered-project-structure
source_dir="$skill_repo/skills/$skill_name"
install_dir="$project_dir/.agents/skills/$skill_name"

if [ ! -f "$source_dir/SKILL.md" ]; then
    printf 'Skill not found at %s\n' "$source_dir" >&2
    exit 1
fi

if [ -e "$install_dir" ] || [ -L "$install_dir" ]; then
    if [ -d "$install_dir" ] && diff -qr "$source_dir" "$install_dir" >/dev/null; then
        printf 'Skill is already installed at %s/SKILL.md\n' "$install_dir"
        exit 0
    fi
    printf 'Existing content found at %s. Review and move the existing copy before reinstalling.\n' "$install_dir" >&2
    exit 1
fi

mkdir -p "$(dirname -- "$install_dir")"
mkdir "$install_dir"
cp -R "$source_dir/." "$install_dir/"
printf 'Installed skill at %s/SKILL.md\n' "$install_dir"
