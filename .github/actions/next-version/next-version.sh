#!/usr/bin/env bash
# Next SemVer from the Conventional Commits since the last tag. Used by reusable-release.yml and
# reusable-version-tag.yml through the next-version action; see the rules there.
# Env: FORCED, BRANCH, PREFIX (tag prefix, default v), PATHS (pathspecs, space-separated: only commits touching them count).
# Writes release, version and previous to $GITHUB_OUTPUT (or stdout).
set -euo pipefail
PREFIX="${PREFIX:-v}"
BRANCH="${BRANCH:-main}"
out="${GITHUB_OUTPUT:-/dev/stdout}"
quoted=$(printf '%s' "$PREFIX" | sed 's/[][\.*^$+?(){}|/]/\\&/g')
semver="^${quoted}(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$"
read -ra pathspec <<< "${PATHS:-}"
git fetch --quiet --tags origin
git fetch --quiet origin "$BRANCH"
tip=$(git rev-parse "origin/$BRANCH")
head=$(git rev-parse HEAD)
release=false next="" previous=""
finish() { printf 'release=%s\nversion=%s\nprevious=%s\n' "$release" "$next" "$previous" >> "$out"; exit 0; }

if ! git merge-base --is-ancestor "$head" "$tip"; then
  echo "::error::$head is not on $BRANCH"; exit 1
fi
previous=$(git -c versionsort.suffix=- tag --list "${PREFIX}*" --merged HEAD --sort=-v:refname | grep -E "$semver" | head -n1 || true)

if [ -n "${FORCED:-}" ]; then
  [[ "$FORCED" =~ $semver ]] || { echo "::error::'$FORCED' is not a SemVer tag like ${PREFIX}1.2.3"; exit 1; }
  next="$FORCED"
else
  if [ "$head" != "$tip" ]; then
    echo "::notice::$head is no longer the tip of $BRANCH; the release of ${tip:0:7} includes it."
    finish
  fi
  if [ -n "$previous" ] && [ "$(git rev-list -n1 "$previous")" = "$head" ]; then
    echo "::notice::$head is already released as $previous."
    finish
  fi
  range="HEAD"; [ -n "$previous" ] && range="${previous}..HEAD"
  bump="none"
  while IFS= read -r -d $'\x1e' commit; do
    commit="${commit#$'\n'}"
    subject="${commit%%$'\x1f'*}"
    body="${commit#*$'\x1f'}"
    if [[ "$subject" =~ ^[a-z]+(\([^\)]*\))?!: ]] || grep -qE '^BREAKING[ -]CHANGE: ' <<< "$body"; then
      bump="major"; break
    elif [[ "$subject" =~ ^feat(\([^\)]*\))?: ]]; then
      bump="minor"
    elif [[ "$subject" =~ ^(fix|perf|revert)(\([^\)]*\))?: ]] && [ "$bump" = none ]; then
      bump="patch"
    fi
  done < <(git log --no-merges --format='%s%x1f%b%x1e' "$range" -- "${pathspec[@]}")
  if [ "$bump" = none ]; then
    echo "::notice::No feat, fix, perf, revert or breaking change since ${previous:-the first commit}: nothing to release."
    finish
  fi
  core="${previous#"$PREFIX"}"; core="${core%%-*}"; [ -n "$core" ] || core=0.0.0
  IFS=. read -r major minor patch <<< "$core"
  if [ -n "$previous" ] && [[ "${previous#"$PREFIX"}" == *-* ]]; then
    next="${PREFIX}$core"
  else
    if [ "$bump" = major ] && [ "$major" = 0 ]; then bump="minor"; fi
    case "$bump" in
      major) next="${PREFIX}$((major + 1)).0.0" ;;
      minor) next="${PREFIX}$major.$((minor + 1)).0" ;;
      patch) next="${PREFIX}$major.$minor.$((patch + 1))" ;;
    esac
  fi
  echo "Bump: $bump"
fi
if git ls-remote --exit-code --tags origin "refs/tags/$next" >/dev/null; then
  echo "::error::$next already exists"; exit 1
fi
release=true
[ -n "${GITHUB_STEP_SUMMARY:-}" ] && echo "### Next version: \`$next\` (previous \`${previous:-none}\`)" >> "$GITHUB_STEP_SUMMARY"
finish
