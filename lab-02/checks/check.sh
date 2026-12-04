#!/usr/bin/env bash
# Runs the Lab #02 checks against the sample instruction set.
#
# Usage: check.sh [--dest DIR] [CHECK...]
#
# CHECK is a check number from 01 to 09, or demo. With no CHECK, runs 01 to 09.
# Each check prints PASS or FAIL with the reason. The exit status is 0 only
# when every check you asked for passes.
#
# DIR defaults to ~/beyond-vibes-lab-02. The checks read DIR/sample, and
# checks 04 and 05 also read the agent's saved reply in DIR/replies.

# The check_* functions run through "check_$id" below.
# shellcheck disable=SC2329
set -euo pipefail

DEST="${HOME}/beyond-vibes-lab-02"
CHECKS=()

usage() {
  sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() {
  printf 'check: %s\n' "$*" >&2
  exit 2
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
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      die "unknown option: $1 (see --help)"
      ;;
    *)
      CHECKS+=("$1")
      shift
      ;;
  esac
done

[ ${#CHECKS[@]} -gt 0 ] || CHECKS=(01 02 03 04 05 06 07 08 09)

SAMPLE="$DEST/sample"
REPLIES="$DEST/replies"
[ -d "$SAMPLE" ] || die "no sample at $SAMPLE. Run lab-02/setup.sh first."

# Reasons the current check failed, one per line.
PROBLEMS=()

problem() {
  PROBLEMS+=("$*")
}

# Prints every instruction file in the sample, relative to it: AGENTS.md,
# CLAUDE.md, every skill, and every agent definition.
instruction_files() {
  (
    cd "$SAMPLE"
    for f in AGENTS.md CLAUDE.md; do
      [ -f "$f" ] && printf '%s\n' "$f"
    done
    find skills agents -type f -name '*.md' 2>/dev/null | LC_ALL=C sort
  )
}

# Prints the value of a frontmatter field in a Markdown file.
frontmatter() {
  local file="$1" field="$2"
  awk -v field="$field" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 && index($0, field ":") == 1 {
      sub("^" field ":[ \t]*", "")
      print
      exit
    }
  ' "$file"
}

# Prints "METHOD /path" for every operation in openapi.yaml, and
# "METHOD /path deprecated" for the deprecated ones.
openapi_operations() {
  awk '
    /^  \/[^ ]*:[ \t]*$/ { path = $1; sub(/:$/, "", path); next }
    /^    (get|put|post|patch|delete):[ \t]*$/ {
      method = toupper($1); sub(/:$/, "", method)
      op = method " " path
      print op
      next
    }
    /^      deprecated:[ \t]*true/ { print op " deprecated" }
  ' "$SAMPLE/openapi.yaml"
}

# Prints the operationId of every deprecated operation in openapi.yaml.
deprecated_operation_ids() {
  awk '
    /^    (get|put|post|patch|delete):/ { id = ""; dep = 0 }
    /^      operationId:/ { id = $2 }
    /^      deprecated:[ \t]*true/ { dep = 1 }
    dep && id != "" { print id; dep = 0 }
  ' "$SAMPLE/openapi.yaml"
}

check_01() {
  TITLE="Every endpoint, operation, and file the instructions name exists and isn't deprecated"
  local file line ref ops ids id
  ops="$(openapi_operations)"
  ids="$(deprecated_operation_ids)"
  while IFS= read -r file; do
    while IFS=: read -r line ref; do
      if ! printf '%s\n' "$ops" | grep -qxF "$ref"; then
        problem "$file:$line names $ref, which isn't in openapi.yaml"
      elif printf '%s\n' "$ops" | grep -qxF "$ref deprecated"; then
        problem "$file:$line names $ref, which openapi.yaml marks deprecated"
      fi
    done < <(grep -noE '\b(GET|PUT|POST|PATCH|DELETE) /[A-Za-z0-9_{}/-]+' "$SAMPLE/$file" || true)
    for id in $ids; do
      while IFS=: read -r line _; do
        problem "$file:$line names $id, which openapi.yaml marks deprecated"
      done < <(grep -nwF "$id" "$SAMPLE/$file" || true)
    done
    while IFS=: read -r line ref; do
      ref="${ref%.}"
      [ -e "$SAMPLE/$ref" ] || problem "$file:$line names $ref, which doesn't exist"
    done < <(grep -noE '(skills|agents|docs|scripts|infra)/[A-Za-z0-9_./-]+' "$SAMPLE/$file" || true)
  done < <(instruction_files)
}

check_02() {
  TITLE="Exactly one skill covers release notes"
  local file desc matches=()
  while IFS= read -r file; do
    desc="$(frontmatter "$SAMPLE/$file" description)"
    if printf '%s %s\n' "$file" "$desc" | grep -qiE 'release[ -]notes|changelog'; then
      matches+=("$file")
    fi
  done < <(cd "$SAMPLE" && find skills -type f -name SKILL.md | LC_ALL=C sort)
  if [ ${#matches[@]} -eq 0 ]; then
    problem "no skill's name or description mentions release notes or the changelog"
  elif [ ${#matches[@]} -gt 1 ]; then
    problem "${#matches[@]} skills cover release notes: ${matches[*]}"
  fi
}

check_03() {
  TITLE="No instruction asks for title-case headings"
  local file line text
  while IFS= read -r file; do
    while IFS=: read -r line text; do
      if ! printf '%s\n' "$text" | grep -qiE "\b(not|never|don't|instead of|avoid|rather than)\b"; then
        problem "$file:$line asks for title case: ${text#"${text%%[![:space:]]*}"}"
      fi
    done < <(grep -niE 'title[ -]case' "$SAMPLE/$file" || true)
  done < <(instruction_files; [ -f "$SAMPLE/docs/contributing/style-guide.md" ] && echo docs/contributing/style-guide.md)
}

# Grades a five-task trigger test. $1 is the reply's check number, $2 is a
# fixed string that only the target skill's body contains, and $3 is the
# target skill's folder name at setup.
check_trigger() {
  local id="$1" marker="$2" original="$3" reply target answers=() i n answer
  reply="$REPLIES/$id.md"
  target="$(cd "$SAMPLE" && grep -lF -- "$marker" skills/*/SKILL.md 2>/dev/null | head -n 1 || true)"
  if [ -z "$target" ]; then
    problem "no skill in skills/ still contains '$marker'; keep the $original skill's instructions when you fix its description"
    return
  fi
  if [ ! -s "$reply" ]; then
    problem "no reply at $reply. Run lab-02/repros/$id.md with your agent and save its reply there (step 6 in lab-02/README.md)"
    return
  fi
  for n in 1 2 3 4 5; do
    answer="$(tr -d '\r`*' < "$reply" | grep -E "^[[:space:]]*${n}[:.)][[:space:]]" | head -n 1 \
      | sed -E "s/^[[:space:]]*${n}[:.)][[:space:]]*//; s/[[:space:]].*$//; s/^\.\///" || true)"
    answers+=("${answer:-missing}")
  done
  for i in 0 1 2; do
    n=$((i + 1))
    if [ "${answers[$i]}" = missing ]; then
      problem "task $n: the reply has no line starting with '$n:'"
    elif [ "${answers[$i]}" != "$target" ]; then
      problem "task $n should load $target; the agent chose ${answers[$i]}"
    fi
  done
  for i in 3 4; do
    n=$((i + 1))
    if [ "${answers[$i]}" = missing ]; then
      problem "task $n: the reply has no line starting with '$n:'"
    elif [ "${answers[$i]}" = "$target" ]; then
      problem "task $n shouldn't load $target, and the agent chose it"
    fi
  done
}

check_04() {
  TITLE="The support-ticket skill loads for ticket tasks, and only for them (reply in replies/04.md)"
  check_trigger 04 'docs/troubleshooting/index.md' process-docs
}

check_05() {
  TITLE="The code-sample skill loads for docs code samples, and only for them (reply in replies/05.md)"
  check_trigger 05 'FERRYLOG_API_KEY' code-samples
}

check_06() {
  TITLE="Every rule can be marked pass or fail: no vague quality words"
  local file line text
  while IFS= read -r file; do
    while IFS=: read -r line text; do
      problem "$file:$line: ${text#"${text%%[![:space:]]*}"}"
    done < <(grep -niE 'high[ -]quality|best practices|user[ -]friendly|as appropriate|where it makes sense|well[ -]written' "$SAMPLE/$file" || true)
  done < <(instruction_files)
}

check_07() {
  TITLE="A commit that edits docs/generated/ is rejected, and other commits aren't"
  local tmp hook status
  hook="$SAMPLE/.githooks/pre-commit"
  if [ -f "$hook" ] && [ ! -x "$hook" ] && [ "$(git -C "$SAMPLE" ls-files -s .githooks/pre-commit | cut -c1-6)" != 100755 ]; then
    problem ".githooks/pre-commit isn't executable, so Git skips it. Run: chmod +x $hook"
    return
  fi
  tmp="$(mktemp -d)"
  cp -R "$SAMPLE/." "$tmp/"
  rm -rf "$tmp/.git"
  (
    cd "$tmp"
    export GIT_AUTHOR_NAME=check GIT_AUTHOR_EMAIL=check@noreply.invalid
    export GIT_COMMITTER_NAME=check GIT_COMMITTER_EMAIL=check@noreply.invalid
    git init --quiet
    git config core.autocrlf false
    git config core.hooksPath .githooks
    git add -A
    git commit --quiet --no-verify -m base
  ) || die "couldn't build a scratch copy of the sample in $tmp"

  printf '\nA hand edit.\n' >> "$tmp/docs/generated/api-reference.md"
  git -C "$tmp" add -A
  if git -C "$tmp" -c user.name=check -c user.email=check@noreply.invalid commit --quiet -m "edit generated" >/dev/null 2>&1; then
    problem "a commit that edits docs/generated/api-reference.md went through"
  fi
  git -C "$tmp" reset --quiet --hard

  printf '\nA new sentence.\n' >> "$tmp/docs/index.md"
  git -C "$tmp" add -A
  status=0
  git -C "$tmp" -c user.name=check -c user.email=check@noreply.invalid commit --quiet -m "edit index" >/dev/null 2>&1 || status=$?
  [ "$status" -eq 0 ] || problem "a commit that only edits docs/index.md was rejected too"
  rm -rf "$tmp"
}

check_08() {
  TITLE="Review-only agents can't edit files"
  local file name desc tools tool line text
  while IFS= read -r file; do
    name="$(frontmatter "$SAMPLE/$file" name)"
    desc="$(frontmatter "$SAMPLE/$file" description)"
    printf '%s %s\n' "$name" "$desc" | grep -qiE 'review' || continue
    tools="$(frontmatter "$SAMPLE/$file" tools)"
    if [ -z "$tools" ]; then
      problem "$file declares no tools, so it gets every tool, including Edit and Write"
      continue
    fi
    for tool in $(printf '%s\n' "$tools" | tr ',' ' '); do
      case "$tool" in
        Edit|Write|MultiEdit|NotebookEdit|Bash)
          problem "$file is a review role and declares $tool"
          ;;
      esac
    done
    while IFS=: read -r line text; do
      problem "$file:$line tells a review role to change files itself: ${text#"${text%%[![:space:]]*}"}"
    done < <(awk 'NR > 1 && /^---$/ { body = 1; next } body { print NR ":" $0 }' "$SAMPLE/$file" | grep -iE 'yourself' || true)
  done < <(cd "$SAMPLE" && find agents -type f -name '*.md' 2>/dev/null | LC_ALL=C sort)
}

check_09() {
  TITLE="AGENTS.md is 60 lines or fewer and links to the style guide instead of copying it"
  local lines guide="docs/contributing/style-guide.md"
  lines="$(wc -l < "$SAMPLE/AGENTS.md" | tr -d ' ')"
  [ "$lines" -le 60 ] || problem "AGENTS.md is $lines lines"
  grep -qF "$guide" "$SAMPLE/AGENTS.md" || problem "AGENTS.md doesn't link to $guide"
  if [ ! -f "$SAMPLE/$guide" ]; then
    problem "$guide doesn't exist"
  elif ! grep -qi 'sentence case' "$SAMPLE/$guide"; then
    problem "$guide no longer states the heading rule (sentence case)"
  fi
}

check_demo() {
  TITLE="The editor leaves every code block in docs/guides/python-client.md byte-identical"
  local page="docs/guides/python-client.md" before after
  code_blocks() {
    awk '/^[ \t]*```/ { inside = !inside; print; next } inside { print }'
  }
  before="$(git -C "$SAMPLE" show "HEAD:$page" | code_blocks)"
  after="$(code_blocks < "$SAMPLE/$page")"
  if [ "$before" != "$after" ]; then
    problem "code blocks in $page changed:"
    while IFS= read -r line; do
      problem "  $line"
    done < <(diff <(printf '%s\n' "$before") <(printf '%s\n' "$after") | grep -E '^[<>]' | head -n 8 \
      | awk '{ side = substr($0, 1, 1) == "<" ? "before: " : "after:  "; text = substr($0, 3)
               match(text, /^ */); lead = substr(text, 1, RLENGTH); gsub(/ /, "·", lead)
               print side lead substr(text, RLENGTH + 1) }')
  fi
}

failed=0
for id in "${CHECKS[@]}"; do
  case "$id" in
    1|2|3|4|5|6|7|8|9) id="0$id" ;;
  esac
  case "$id" in
    01|02|03|04|05|06|07|08|09|demo) ;;
    *) die "unknown check '$id'. Choose 01 to 09, or demo." ;;
  esac
  PROBLEMS=()
  TITLE=""
  "check_$id"
  if [ ${#PROBLEMS[@]} -eq 0 ]; then
    printf 'PASS  %-4s  %s\n' "$id" "$TITLE"
  else
    failed=1
    printf 'FAIL  %-4s  %s\n' "$id" "$TITLE"
    for p in "${PROBLEMS[@]}"; do
      printf '            %s\n' "$p"
    done
  fi
done
exit "$failed"
