---
name: code-audit
description: Find inconsistencies in a pull request or a whole codebase. Four fixed reviewers report findings, then one Opus checker uses pstack interrogate to test every finding by running it. Use for /code-audit, "audit this PR" or "audit the codebase".
---

# Code audit

The main job is to find **inconsistencies** in the code: places where the same thing is done in different ways, where the code breaks its own patterns or rules, and where parts disagree with each other.

The lineup is fixed. Do not ask the user which reviewers or models to use.

| Step | Who | Skill | Model | ID code |
|---|---|---|---|---|
| 1 | Reviewer | `structural-design-principles` | Opus | `SDP-OPUS` |
| 1 | Reviewer | `codeprobe` | Opus | `PROBE-OPUS` |
| 1 | Reviewer | `codeprobe` | Fable | `PROBE-FABLE` |
| 1 | Reviewer | `clean-code-davila7` | Opus | `CCD-OPUS` |
| 2 | Checker, one for all findings | `pstack:interrogate` | Opus | — |

How to start each model:
- **Opus:** use the `Agent` tool with `subagent_type: "general-purpose"`, `model: "opus"` and `run_in_background: true`.
- **Fable:** use `mcp__t3-code__delegate_task` with `target: {providerInstanceId: "claudeAgent", model: "claude-fable-5-2", options: {effort: "high"}}`. If Fable 5.2 or high effort is not available, stop and tell the user; never fall back to another model.

Each reviewer and the checker is its own subagent. Never merge two of them into one agent, and never do a reviewer's or the checker's job yourself.

## Step 0: set up

1. **Scope.** Work it out from the user's message:
   - a **pull request** (a number, a link or a branch), or the **whole codebase**;
   - **which repos.** Use the repos the user names. If they name none, use the git repo of the working directory and every workspace folder that is a git repo.

   If the scope is unclear, ask the user before going on.
2. **Folder.** Set `A = <working directory>/build-artifacts/audit-<today, YYYY-MM-DD>`. If it already exists, add `-2`, `-3` and so on. Make `A/code`, `A/findings`, `A/verdicts` and `A/scratch`.
3. **Read-only copy of the code** for each repo, at `A/code/<repo name>`:
   - **Whole codebase:** fetch, then `git worktree add --detach A/code/<repo> origin/<default branch>`.
   - **Pull request given by number or link:** fetch the PR head (`git fetch origin pull/<n>/head`), then `git worktree add --detach A/code/<repo> FETCH_HEAD`.
   - **Branch:** `git worktree add --detach A/code/<repo> origin/<branch>`. If the branch was never pushed, use the local branch.

   Record each full commit SHA and each repo's GitHub URL (from `git remote get-url origin`, or "none").
4. **Open issues.** If `gh` works for a repo, write its open issues to `A/open-issues-<repo>.txt` with `gh issue list -R <owner>/<repo> --state open --limit 200`.
5. **Fill in the two briefs.** Copy `reviewer-brief.md` and `checker-brief.md` from this skill's folder into `A`. In both copies, replace:
   - `{{A}}` with the folder path;
   - `{{CODE_TABLE}}` with one row per repo: `| <repo> | A/code/<repo> | <commit> | <GitHub URL> |`;
   - `{{SCOPE}}` with one of these:
     - for a PR or branch: "Pull request #<n> (<link>) in <repo>: the changes from `<base>` to `<head>`. Review these changes, and compare them with the rest of the code to find where they are inconsistent with it", then the list of changed files from `git diff --name-only <merge base> <head>`;
     - otherwise: "The whole codebase of every repo in the table".

## Step 1: four reviewers, all at once

Start all four in one message. Each gets exactly this task, with only its own skill and ID code filled in. Never change this text:

> Your skill is **<skill>** (`~/.claude/skills/<skill>/`). Your ID code is **<ID code>**. Use this skill to go through the code in scope and find all the issues, above all inconsistencies. Follow `<A>/reviewer-brief.md` for the scope, where the code is, and how to write your findings.

The four rows:
- `structural-design-principles`, `SDP-OPUS`
- `codeprobe`, `PROBE-OPUS`
- `codeprobe`, `PROBE-FABLE`
- `clean-code-davila7`, `CCD-OPUS`

If a reviewer stops early, for example on a usage limit:
- resume it with `SendMessage` (Opus) or a new `delegate_task` (Fable);
- tell it to continue from its existing findings file;
- do not start step 2 until all four have replied with their summary.

## Step 2: one checker

When all four reviewers are done:
1. Count the findings: every `### <ID> — ` heading in `A/findings/`.
2. Start the checker (Opus) with exactly this task:

> Use the `pstack:interrogate` skill: invoke it with the Skill tool, or, if that is not possible, read the newest `~/.claude/plugins/cache/pstack-claude/pstack/*/skills/interrogate/SKILL.md`. Follow `<A>/checker-brief.md`. There are **<N>** findings in `<A>/findings/`. Test every one of them by running something: all <N>, with no exceptions.

When it finishes:
1. Count the rows in `A/verdicts/verify.md`.
2. If any finding ID is missing, or any row has no command, resume the checker and name the missing IDs. Repeat until all <N> have a row and a run.

## Step 3: report

Write `A/REPORT.md`. Take every number from the checker's file.

1. **Numbers:**
   - findings reported, and how many were confirmed, adjusted, false positive or unproven;
   - the same counts for each reviewer;
   - how many real problems are left once findings that name the same problem are counted once (the checker's "Same problem as" column).
2. **Bugs and security gaps first**, then the other confirmed problems, highest severity first. For each, give:
   - what goes wrong, in plain words;
   - the checker's command and output;
   - the open issue that covers it, or "none".
3. **False positives**, each with the checker's reason.
4. **Who found what:** one table, one row per real problem, with a column for each reviewer.
5. **Suggested issues.** List each with a title and one line on why. Do not file any; the user picks.
6. **Questions only the owner can answer.**

Reply to the user with:
- the report path;
- the counts;
- the confirmed bugs;
- the questions.

Leave the worktrees in `A/code` in place, and ask the user before removing them.
