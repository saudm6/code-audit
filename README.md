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

Install these before using the skill:

- The [pstack](https://github.com/michael-denyer/pstack-claude) plugin
- These 3 skills, each in its own folder in `~/.claude/skills/`:

  | Skill name code-audit uses | Where to get it |
  |---|---|
  | `structural-design-principles` | [TheBushidoCollective/han](https://github.com/TheBushidoCollective/han/tree/main/plugins/core/skills/structural-design-principles) |
  | `codeprobe` | [machineroom-dev/codeprobe](https://github.com/machineroom-dev/codeprobe/tree/main/skills/codeprobe), with its `codeprobe-*` sub-skills from the same [`skills/`](https://github.com/machineroom-dev/codeprobe/tree/main/skills) folder |
  | `clean-code-davila7` | [davila7/claude-code-templates](https://github.com/davila7/claude-code-templates/tree/main/cli-tool/components/skills/development/clean-code) |

  The davila7 skill is published as `clean-code`. Install it in a folder named `clean-code-davila7` and change `name: clean-code` to `name: clean-code-davila7` at the top of its `SKILL.md`, because code-audit calls it by that name.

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
