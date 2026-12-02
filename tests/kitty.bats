#!/usr/bin/env bats

@test "kitty.conf includes a theme file that exists" {
  dir="$HOME/.config/kitty"
  includes=$(awk '$1 == "include" {print $2}' "$dir/kitty.conf")
  [ -n "$includes" ]
  for file in $includes; do
    [ -f "$dir/$file" ]
  done
  # At least one include has to actually set the colors.
  for file in $includes; do
    grep -q '^foreground' "$dir/$file" && return 0
  done
  return 1
}
