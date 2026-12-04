#!/usr/bin/env bash
# Builds the Lab #02 workspace.
#
# Usage: setup.sh [--dest DIR] [--force]
#
# Creates two folders in DIR:
#   sample/   a Git repository holding the sample docs project and its agent
#             instructions; you and your agent work here
#   replies/  where you save the agent's replies to the trigger tests
#
# DIR defaults to ~/beyond-vibes-lab-02, a separate folder next to this clone,
# so an agent working in sample/ can't read the checks.

set -euo pipefail

LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/beyond-vibes-lab-02"
FORCE=0

usage() {
  sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() {
  printf 'setup: %s\n' "$*" >&2
  exit 1
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dest)
      [ $# -ge 2 ] || die "--dest needs a directory"
      DEST="$2"
      shift 2
      ;;
    --dest=*)
      DEST="${1#--dest=}"
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1 (see --help)"
      ;;
  esac
done

command -v git >/dev/null 2>&1 || die "Git is required. Install it, then run setup again."

target="$DEST/sample"
if [ -e "$target" ] && [ "$FORCE" -eq 0 ]; then
  if [ -t 0 ]; then
    printf '%s already exists. Replace it, discarding your fixes and commits? [y/N] ' "$target"
    read -r answer
    case "$answer" in
      y|Y|yes|YES) ;;
      *) echo "Kept $target."; exit 0 ;;
    esac
  else
    die "$target already exists. Run again with --force to replace it."
  fi
fi

echo "Setting up the sample ..."
mkdir -p "$DEST/replies"
staging="$DEST/.staging-sample-$$"
rm -rf "$staging"
trap "rm -rf '$staging'" EXIT
cp -R "$LAB_DIR/sample" "$staging"
chmod +x "$staging"/scripts/*.sh

git init --quiet "$staging"
git -C "$staging" symbolic-ref HEAD refs/heads/main
git -C "$staging" config core.autocrlf false
# Your own Git identity signs your fixes. Fall back to a lab identity only if Git has none.
if [ -z "$(git -C "$staging" config user.email || true)" ]; then
  git -C "$staging" config user.name "Lab attendee"
  git -C "$staging" config user.email "attendee@noreply.invalid"
fi
git -C "$staging" add -A
GIT_AUTHOR_NAME="Beyond Vibes AI Lab" GIT_AUTHOR_EMAIL="lab@noreply.invalid" \
GIT_COMMITTER_NAME="Beyond Vibes AI Lab" GIT_COMMITTER_EMAIL="lab@noreply.invalid" \
GIT_AUTHOR_DATE="2026-12-01T00:00:00+00:00" GIT_COMMITTER_DATE="2026-12-01T00:00:00+00:00" \
  git -C "$staging" commit --quiet -m "Ferrylog docs as the team left them"

rm -rf "$target"
mv "$staging" "$target"
trap - EXIT
printf '  done: %s\n' "$target"

cat <<EOF

The sample is ready in $target
Save your agent's trigger-test replies in $DEST/replies

Next, check that your agent reads the sample's AGENTS.md
(step 4 in lab-02/README.md): start it in $target
and ask it "Which command previews the docs site?"
EOF
