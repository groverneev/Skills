#!/bin/zsh
# Links every skill folder in this directory into Claude Code and Codex.
# A skill = a subfolder containing SKILL.md, either at the top level (./foo/SKILL.md)
# or inside a repo/submodule's skills/ folder (./repo/skills/foo/SKILL.md).
# Run again after adding a skill. Also removes links whose skill was deleted,
# and repoints links into this folder whose skill moved.
# Update submodule skills with: git submodule update --remote

SRC="${0:A:h}"
TARGETS=("$HOME/.claude/skills" "$HOME/.codex/skills")

skills=( "$SRC"/*/SKILL.md(N:h) "$SRC"/*/skills/*/SKILL.md(N:h) )

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"

  # Remove stale links that point into this folder but no longer hold a skill
  for link in "$target"/*(N@); do
    dest="$(readlink "$link")"
    if [[ "$dest" == "$SRC"/* && ! -f "$link/SKILL.md" ]]; then
      rm "$link" && echo "removed stale: $link"
    fi
  done

  # Link each skill
  for skill in "${skills[@]}"; do
    name="${skill:t}"
    link="$target/$name"
    if [[ -L "$link" ]]; then
      [[ "$(readlink "$link")" == "$skill" ]] && continue  # already linked
      if [[ "$(readlink "$link")" == "$SRC"/* ]]; then
        rm "$link"  # points into this folder but at an old location
      else
        echo "skipped $name: $link links somewhere else"; continue
      fi
    elif [[ -e "$link" ]]; then
      echo "skipped $name: $link already exists and is not a link"; continue
    fi
    ln -s "$skill" "$link" && echo "linked $name -> $target"
  done
done
