#!/usr/bin/env bash
# Install the skills in this repository into Claude Code.
#
#   ./install.sh                  install every skill for your user (~/.claude/skills)
#   ./install.sh --project        install into the current project (./.claude/skills)
#   ./install.sh --project DIR    install into another project
#   ./install.sh NAME [NAME...]   install only the named skills
#   ./install.sh --list           show the skills in this repository
#   ./install.sh --uninstall      remove the skills this repository provides
#
# An existing skill with the same name is moved to a backup folder first.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/skills"
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
action="install"
names=()

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --project)
      if [ $# -gt 1 ] && [ "${2#-}" = "$2" ] && [ -d "$2" ]; then
        dest="$(cd "$2" && pwd)/.claude/skills"; shift
      else
        dest="$PWD/.claude/skills"
      fi ;;
    --uninstall) action="uninstall" ;;
    --list) action="list" ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) names+=("$1") ;;
  esac
  shift
done

[ -d "$src" ] || { echo "No skills/ folder next to this script. Run it from a clone of the repository." >&2; exit 1; }

if [ ${#names[@]} -eq 0 ]; then
  for d in "$src"/*/; do
    [ -f "$d/SKILL.md" ] && names+=("$(basename "$d")")
  done
fi
[ ${#names[@]} -gt 0 ] || { echo "No skills found in $src" >&2; exit 1; }

if [ "$action" = "list" ]; then
  printf '%s\n' "${names[@]}"
  exit 0
fi

backup_root="$(dirname "$dest")/skills-backup"
stamp="$(date +%Y%m%d-%H%M%S)-$$"

for name in "${names[@]}"; do
  case "$name" in */*|.*|"") echo "Invalid skill name: $name" >&2; exit 2 ;; esac
  [ -f "$src/$name/SKILL.md" ] || { echo "No such skill in this repository: $name" >&2; exit 1; }
  target="$dest/$name"

  if [ "$action" = "uninstall" ]; then
    if [ -e "$target" ]; then
      mkdir -p "$backup_root"
      mv "$target" "$backup_root/$name-$stamp"
      echo "Removed $name (kept a copy in $backup_root/$name-$stamp)"
    else
      echo "$name is not installed in $dest"
    fi
    continue
  fi

  mkdir -p "$dest"
  if [ -e "$target" ]; then
    mkdir -p "$backup_root"
    mv "$target" "$backup_root/$name-$stamp"
    echo "Existing $name moved to $backup_root/$name-$stamp"
  fi
  cp -R "$src/$name" "$target"
  echo "Installed $name -> $target"
done

if [ "$action" = "install" ]; then
  echo
  echo "Done. Start a new Claude Code session, then type /${names[0]} <your task>."
fi
