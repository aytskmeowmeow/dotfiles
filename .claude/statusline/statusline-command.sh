#!/usr/bin/env bash
# Claude Code statusLine command
# Inspired by starship config: OS / directory / git branch+status / model / context

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
model=$(echo "$input" | jq -r '.model.display_name // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# --- Directory (shorten home to ~, truncate to last 3 components)
short_dir=$(echo "$cwd" | sed "s|^$HOME|~|")
truncated=$(echo "$short_dir" | awk -F/ '{
  n=NF; if(n<=3){print $0} else {
    printf " /"
    for(i=n-2;i<=n;i++) printf "%s%s", $i, (i<n ? "/" : "")
    print ""
  }
}')

# --- Git info (skip optional locks)
git_branch=""
git_status_str=""
if git -C "$cwd" rev-parse --is-inside-work-tree --no-optional-locks 2>/dev/null | grep -q true; then
  git_branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  modified=$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | grep -c "^[^?]")
  untracked=$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | grep -c "^??")
  git_status_str=""
  [ "$modified" -gt 0 ] 2>/dev/null && git_status_str="!${modified}"
  [ "$untracked" -gt 0 ] 2>/dev/null && git_status_str="${git_status_str}?${untracked}"
fi

# --- Context usage bar
ctx_str=""
if [ -n "$used_pct" ]; then
  pct_int=$(printf "%.0f" "$used_pct")
  ctx_str="ctx:${pct_int}%"
fi

# --- Assemble output with ANSI colors (dimmed-friendly)
# Colors: blue=directory, cyan=git branch, yellow=git status, green=model, magenta=context
RESET='\033[0m'
BLUE='\033[34m'
CYAN='\033[36m'
YELLOW='\033[33m'
GREEN='\033[32m'
MAGENTA='\033[35m'

parts=""

# Directory
parts="${parts}$(printf "${BLUE}%s${RESET}" "$truncated")"

# Git
if [ -n "$git_branch" ]; then
  parts="${parts} $(printf "${CYAN} %s${RESET}" "$git_branch")"
  if [ -n "$git_status_str" ]; then
    parts="${parts} $(printf "${YELLOW}[%s]${RESET}" "$git_status_str")"
  fi
fi

# Model
if [ -n "$model" ]; then
  parts="${parts} $(printf "${GREEN}%s${RESET}" "$model")"
fi

# Context
if [ -n "$ctx_str" ]; then
  parts="${parts} $(printf "${MAGENTA}%s${RESET}" "$ctx_str")"
fi

printf "%b" "$parts"
