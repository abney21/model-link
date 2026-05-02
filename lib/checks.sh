#!/usr/bin/env bash
# Shared helpers for model-link. Sourced by bin/model-link, never executed.

log() {
  printf '%s\n' "$*" >&2
}

debug() {
  if [ "${VERBOSE:-0}" -eq 1 ]; then
    printf '  %s\n' "$*" >&2
  fi
}

die() {
  printf 'model-link: %s\n' "$*" >&2
  exit 1
}

warn() {
  printf 'model-link: warning: %s\n' "$*" >&2
}

strip_quotes() {
  printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//"
}

expand_tilde() {
  local path="$1"
  if [ "$path" = "~" ]; then
    printf '%s' "$HOME"
  elif [ "${path:0:2}" = "~/" ]; then
    printf '%s/%s' "$HOME" "${path:2}"
  else
    printf '%s' "$path"
  fi
}

require_dir() {
  local path="$1"
  local label="${2:-path}"
  if [ ! -e "$path" ]; then
    die "$label does not exist: $path"
  fi
  if [ ! -d "$path" ]; then
    die "$label is not a directory: $path"
  fi
}

realpath_portable() {
  ( cd -- "$1" && pwd -P )
}

ensure_writable() {
  local dir="$1"
  local parent="$dir"
  if [ -d "$dir" ]; then
    if [ ! -w "$dir" ]; then
      die "cache root is not writable: $dir"
    fi
    return 0
  fi
  while [ ! -e "$parent" ]; do
    parent=$(dirname -- "$parent")
  done
  if [ ! -w "$parent" ]; then
    die "cannot create cache root under $parent"
  fi
}
