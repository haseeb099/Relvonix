#!/usr/bin/env bash
# Shared tenant-slug validation for deploy/tenant scripts.
# A tenant slug must be a lowercase DNS label of 3-32 characters ([a-z0-9-],
# starting and ending with a letter or digit) and must not be a reserved name.
# Because '-' is the only non-alphanumeric character allowed, the slug is safe to
# interpolate into file paths, Docker project names and SQL identifiers.
RELVO_RESERVED_SLUGS="app admin api apps docs status www mail billing support relvo relvonix auth login"

relvo_validate_slug() {
  local slug="${1-}" r
  if ! [[ "$slug" =~ ^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$ ]] || [[ "$slug" == *--* ]]; then
    echo "ERROR: Invalid tenant slug '$slug'. Must be a lowercase DNS label (3-32 chars, [a-z0-9-], no leading/trailing hyphen)." >&2
    return 1
  fi
  for r in $RELVO_RESERVED_SLUGS; do
    if [[ "$slug" == "$r" ]]; then
      echo "ERROR: Tenant slug '$slug' is reserved." >&2
      return 1
    fi
  done
  return 0
}
