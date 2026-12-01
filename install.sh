#!/usr/bin/env bash
# Install the skills in this repository for Claude Code, Codex, Cursor,
# OpenCode, and Antigravity CLI (agy).
#
# Default: user scope, symlinks, every agent, every skill.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

AGENTS=()
SKILL_ARGS=()
SCOPE="user"
PROJECT=""
MODE="link"
FORCE=0
DRY_RUN=0
UNINSTALL=0
CHECK=0
LIST=0

usage() {
  cat <<'EOF'
Install portable Agent Skills for Claude Code, Codex, Cursor, OpenCode, and agy.

Usage:
  ./install.sh [options] [skill...]

Options:
  -a, --agent LIST    Agents to install for: claude, codex, cursor, opencode,
                      agy, all. Accepts commas or repeated flags. Default: all.
  -p, --project DIR   Install into a project instead of the user home.
  -c, --copy          Copy skills instead of symlinking them.
  -f, --force         Replace existing files or links that this script did not create.
  -n, --dry-run       Print what would happen without changing anything.
  -u, --uninstall     Remove the selected skills from the selected agents.
      --check         Validate every skill for cross-agent compatibility and exit.
  -l, --list          Show agents, install paths, and discovered skills.
  -h, --help          Show this help.

Examples:
  ./install.sh
  ./install.sh --agent claude
  ./install.sh --agent codex,cursor,opencode
  ./install.sh --agent all --copy
  ./install.sh --project .
  ./install.sh --uninstall --agent claude
  ./install.sh --check

Without skill arguments, every directory containing SKILL.md is installed.
EOF
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

note() {
  printf '%s\n' "$*"
}

# ---------------------------------------------------------------- discovery

discover_skills() {
  local dir
  for dir in "$REPO_DIR"/*/; do
    [ -f "${dir}SKILL.md" ] && basename "$dir"
  done | sort
}

selected_skills() {
  if [ ${#SKILL_ARGS[@]} -gt 0 ]; then
    printf '%s\n' "${SKILL_ARGS[@]}"
  else
    discover_skills
  fi
}

# ---------------------------------------------------------------- validation

validate_skills() {
  local failed=0
  local skills
  skills="$(discover_skills)"
  if [ -z "$skills" ]; then
    die "no skills found (expected <name>/SKILL.md)"
  fi

  local skill file frontmatter name description size before
  while IFS= read -r skill; do
    before=$failed
    file="$REPO_DIR/$skill/SKILL.md"
    frontmatter="$(mktemp)"
    sed -n '1,/^---$/p' "$file" | sed '1d;$d' > "$frontmatter"

    if [ "$(head -n 1 "$file")" != "---" ]; then
      printf 'FAIL %s: SKILL.md must start with YAML frontmatter\n' "$skill"
      failed=1
    fi
    if [ "$(grep -c '^---$' "$file")" -lt 2 ]; then
      printf 'FAIL %s: frontmatter has no closing ---\n' "$skill"
      failed=1
    fi

    name="$(sed -n 's/^name:[[:space:]]*//p' "$frontmatter" | head -n 1 | sed 's/^["'\'']//;s/["'\'']$//')"
    description="$(sed -n 's/^description:[[:space:]]*//p' "$frontmatter" | head -n 1)"

    if [ -z "$name" ]; then
      printf 'FAIL %s: missing name in frontmatter\n' "$skill"
      failed=1
    else
      case "$name" in
        *[!a-z0-9-]*) printf 'FAIL %s: name must be lowercase letters, numbers, and hyphens\n' "$skill"; failed=1 ;;
      esac
      [ "$name" = "$skill" ] || { printf 'FAIL %s: name "%s" must match the folder name\n' "$skill" "$name"; failed=1; }
    fi

    if [ -z "$description" ]; then
      printf 'FAIL %s: missing description in frontmatter\n' "$skill"
      failed=1
    fi

    size=$(wc -c < "$file" | tr -d ' ')
    if [ "$size" -ge 24000 ]; then
      printf 'FAIL %s: SKILL.md is %s bytes, agy truncates at 24000\n' "$skill" "$size"
      failed=1
    fi

    # Relative paths the skill tells the agent to read.
    local ref
    while IFS= read -r ref; do
      [ -z "$ref" ] && continue
      case "$ref" in
        http://*|https://*|mailto:*|"#"*) continue ;;
      esac
      if [ ! -e "$REPO_DIR/$skill/$ref" ]; then
        printf 'FAIL %s: referenced path does not exist: %s\n' "$skill" "$ref"
        failed=1
      fi
    done < <(
      grep -oE '`(references|scripts|assets|examples)/[^`]+`' "$file" 2>/dev/null \
        | tr -d '`' | sort -u
      grep -oE '\]\((references|scripts|assets|examples)/[^)#]+' "$file" 2>/dev/null \
        | sed 's/^](//' | sort -u
    )

    rm -f "$frontmatter"
    if [ "$failed" -eq "$before" ]; then
      printf 'ok   %s\n' "$skill"
    fi
  done <<< "$skills"

  return "$failed"
}

# ---------------------------------------------------------------- targets

normalize_agents() {
  local requested=("$@")
  [ ${#requested[@]} -eq 0 ] && requested=("all")

  local agent
  for agent in "${requested[@]}"; do
    case "$agent" in
      all) AGENTS=(claude codex cursor opencode agy) ;;
      claude|codex|cursor|opencode|agy) AGENTS+=("$agent") ;;
      antigravity) AGENTS+=("agy") ;;
      *) die "unknown agent: $agent (use claude, codex, cursor, opencode, agy, or all)" ;;
    esac
  done
}

# Claude has its own directory. Codex, Cursor, and OpenCode all read the
# shared Agent Skills directory, so install once there. agy uses its global
# customization root.
target_dir() {
  local agent="$1"
  if [ "$SCOPE" = "project" ]; then
    case "$agent" in
      claude) printf '%s/.claude/skills' "$PROJECT" ;;
      codex|cursor|opencode|agy) printf '%s/.agents/skills' "$PROJECT" ;;
    esac
  else
    case "$agent" in
      claude) printf '%s/.claude/skills' "$HOME" ;;
      codex|cursor|opencode) printf '%s/.agents/skills' "$HOME" ;;
      agy) printf '%s/.gemini/config/skills' "$HOME" ;;
    esac
  fi
}

# ---------------------------------------------------------------- actions

add_unique() {
  local value="$1" existing
  shift
  for existing in "$@"; do
    [ "$existing" = "$value" ] && return 0
  done
  return 1
}

main() {
  local parts
  while [ $# -gt 0 ]; do
    case "$1" in
      -a|--agent)
        [ $# -ge 2 ] || die "--agent needs a value"
        IFS=',' read -r -a parts <<< "$2"
        if [ ${#parts[@]} -gt 0 ]; then AGENTS+=("${parts[@]}"); fi
        shift 2
        ;;
      --agent=*)
        IFS=',' read -r -a parts <<< "${1#*=}"
        if [ ${#parts[@]} -gt 0 ]; then AGENTS+=("${parts[@]}"); fi
        shift
        ;;
      -p|--project)
        [ $# -ge 2 ] || die "--project needs a directory"
        SCOPE="project"
        PROJECT="$2"
        shift 2
        ;;
      --project=*)
        SCOPE="project"
        PROJECT="${1#*=}"
        shift
        ;;
      -c|--copy) MODE="copy"; shift ;;
      -f|--force) FORCE=1; shift ;;
      -n|--dry-run) DRY_RUN=1; shift ;;
      -u|--uninstall) UNINSTALL=1; shift ;;
      --check) CHECK=1; shift ;;
      -l|--list) LIST=1; shift ;;
      -h|--help) usage; exit 0 ;;
      --) shift; SKILL_ARGS+=("$@"); break ;;
      -*) die "unknown option: $1 (see --help)" ;;
      *) SKILL_ARGS+=("$1"); shift ;;
    esac
  done

  if [ "$CHECK" -eq 1 ]; then
    validate_skills
    exit $?
  fi

  local all_skills
  all_skills="$(discover_skills)"
  [ -n "$all_skills" ] || die "no skills found (expected <name>/SKILL.md)"

  if [ "$LIST" -eq 1 ]; then
    note "Repository: $REPO_DIR"
    note "Skills:"
    printf '  %s\n' $all_skills
    note ""
    note "User scope:"
    note "  claude             ~/.claude/skills"
    note "  codex, cursor,     ~/.agents/skills (shared to avoid duplicate IDs)"
    note "  opencode"
    note "  agy                ~/.gemini/config/skills"
    note ""
    note "Project scope (--project DIR):"
    note "  claude             DIR/.claude/skills"
    note "  codex, cursor,     DIR/.agents/skills (shared)"
    note "  opencode, agy"
    exit 0
  fi

  if [ ${#AGENTS[@]} -gt 0 ]; then
    normalize_agents "${AGENTS[@]}"
  else
    normalize_agents
  fi

  if [ "$SCOPE" = "project" ]; then
    [ -n "$PROJECT" ] || die "--project needs a directory"
    PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || die "project directory does not exist: $PROJECT"
  fi

  local skills
  skills="$(selected_skills)"

  # Resolve the distinct target directories once.
  local targets=()
  local agent dir
  for agent in "${AGENTS[@]}"; do
    dir="$(target_dir "$agent")"
    if [ ${#targets[@]} -eq 0 ] || ! add_unique "$dir" "${targets[@]}"; then
      targets+=("$dir")
    fi
  done

  local skill src dest current
  local installed=0 skipped=0 removed=0

  for dir in "${targets[@]}"; do
    if [ "$UNINSTALL" -eq 0 ] && [ "$DRY_RUN" -eq 0 ]; then
      mkdir -p "$dir"
    fi

    while IFS= read -r skill; do
      src="$REPO_DIR/$skill"
      dest="$dir/$skill"

      if [ "$UNINSTALL" -eq 1 ]; then
        if [ -L "$dest" ]; then
          current="$(readlink "$dest")"
          case "$current" in
            "$REPO_DIR"/*)
              if [ "$DRY_RUN" -eq 1 ]; then note "would remove $dest"; else rm "$dest"; fi
              removed=$((removed + 1))
              ;;
            *)
              note "skip $dest (link points outside this repository)"
              skipped=$((skipped + 1))
              ;;
          esac
        elif [ -e "$dest" ]; then
          if [ "$FORCE" -eq 1 ]; then
            if [ "$DRY_RUN" -eq 1 ]; then note "would remove $dest"; else rm -rf "$dest"; fi
            removed=$((removed + 1))
          else
            note "skip $dest (not a symlink; use --force to remove)"
            skipped=$((skipped + 1))
          fi
        fi
        continue
      fi

      if [ -L "$dest" ]; then
        current="$(readlink "$dest")"
        if [ "$current" = "$src" ]; then
          note "ok   $dest"
          skipped=$((skipped + 1))
          continue
        fi
        if [ "$FORCE" -eq 0 ]; then
          note "skip $dest (already links to $current; use --force to replace)"
          skipped=$((skipped + 1))
          continue
        fi
        if [ "$DRY_RUN" -eq 1 ]; then note "would replace $dest"; else rm "$dest"; fi
      elif [ -e "$dest" ]; then
        if [ "$FORCE" -eq 0 ]; then
          note "skip $dest (already exists; use --force to replace)"
          skipped=$((skipped + 1))
          continue
        fi
        if [ "$DRY_RUN" -eq 1 ]; then note "would replace $dest"; else rm -rf "$dest"; fi
      fi

      if [ "$DRY_RUN" -eq 1 ]; then
        if [ "$MODE" = "link" ]; then
          note "would link $src -> $dest"
        else
          note "would copy $src -> $dest"
        fi
      elif [ "$MODE" = "link" ]; then
        ln -s "$src" "$dest"
        note "link $dest -> $src"
      else
        cp -R "$src" "$dest"
        find "$dest" -name .DS_Store -delete 2>/dev/null || true
        note "copy $dest"
      fi
      installed=$((installed + 1))
    done <<< "$skills"
  done

  if [ "$UNINSTALL" -eq 1 ]; then
    note "Removed $removed skill entr$( [ "$removed" -eq 1 ] && echo y || echo ies), skipped $skipped."
  else
    note "Installed $installed skill entr$( [ "$installed" -eq 1 ] && echo y || echo ies), skipped $skipped."
  fi
}

main "$@"
