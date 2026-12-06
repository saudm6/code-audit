# code-audit

A Claude Code skill that audits a pull request or a whole codebase for **inconsistencies**: places where the same thing is done in different ways, where code breaks its own patterns or rules, and where parts disagree with each other.

## How it works

1. **Set up.** The skill works out the scope (a PR, a branch or the whole codebase), makes read-only git worktrees of the code, and saves the repo's open issues.
2. **Four reviewers.** Four subagents review the code in parallel. Each uses a different skill:

   | ID code | Skill | Model |
   |---|---|---|
   | `SDP-OPUS` | `structural-design-principles` | Opus |
   | `PROBE-OPUS` | `codeprobe` | Opus |
   | `PROBE-FABLE` | `codeprobe` | Fable 5.2 (high effort) |
   | `CCD-OPUS` | `clean-code-davila7` | Opus |

3. **One checker.** An Opus subagent uses `pstack:interrogate` to test every finding by running something. Each finding is marked confirmed, adjusted, false positive or unproven.
4. **Report.** The skill writes `REPORT.md` with the counts, confirmed bugs and security gaps first, false positives with reasons, which reviewer found what, suggested issues (none are filed), and open questions for the owner.

Everything goes in `build-artifacts/audit-<date>/` in the working directory.

## Requirements

- [Claude Code](https://claude.com/claude-code)
- Access to the Opus and Fable 5.2 models
- The [pstack](https://github.com/michael-denyer/pstack-claude) plugin, for `pstack:interrogate`
- These skills, installed in `~/.claude/skills/`:
  - `structural-design-principles`
  - `codeprobe`
  - `clean-code-davila7`
- `git`, `bash`, and the GitHub CLI (`gh`) for reading open issues

## Install

```bash
git clone https://github.com/saudm6/code-audit ~/.claude/skills/code-audit
```

## Use

In Claude Code:

```
/code-audit                  # the whole codebase of the current repo
/code-audit 42               # pull request #42
/code-audit my-branch        # a branch
```

You can also just ask: "audit this PR" or "audit the codebase".

## Files

| File | Purpose |
|---|---|
| `SKILL.md` | The steps Claude follows |
| `reviewer-brief.md` | The brief each reviewer gets |
| `checker-brief.md` | The brief the checker gets |
| `make-runnable-copy.sh` | Makes a writable copy of the read-only code for the checker to run things in |
