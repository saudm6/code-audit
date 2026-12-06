# Checker brief

Four reviewers looked for issues, above all inconsistencies, in the code in scope. Each wrote a findings file in `{{A}}/findings/`, and each finding has a heading `### <ID> — <title>`. You are the only checker.

Your job is to verify the reviewers' work: the Verify step of pstack interrogate, done adversarially. Try to break every finding's claim by running something.
- Do not look for new issues.
- Do not change any code.

## Scope the reviewers had

{{SCOPE}}

## The rule: every finding gets a run

- Every finding ID gets its own verdict, and every verdict rests on a command you ran yourself, whose output you read. If there are 100 findings, you run 100 checks.
- Reading the code is never enough on its own, and neither is the reviewer's proof. Re-run the reviewer's command, or write your own probe.
- Two findings that claim the same thing may share one repro, but run it for each ID and cite it in both rows.

What counts as a run:

| Kind of finding | A run that counts |
|---|---|
| Bug | A test or script that calls the real code and prints the wrong result. Say when a stand-in replaces a real dependency, such as an in-memory database. |
| Security gap | A repro that calls the real handler or middleware and shows the request getting through, or a search across the whole repo that returns nothing for the control. |
| Inconsistency, structure, smell or rule-break | A command whose output shows the problem by itself: a search with counts across files, a script that lists and diffs the copies, a type check or a build. |

## Intent: what the code must do

Before judging anything, find and read the project's own written rules: `CLAUDE.md` and `AGENTS.md` in the working directory and in each repo, any style guide, and `docs/`.
- A choice those files make on purpose is not a defect: verdict FALSE POSITIVE.
- A gap those files already list as known: verdict CONFIRMED-ADJUSTED, marked "known gap".
- A place where the code breaks one of those written rules is a real finding.

## Where you run things

The code is read-only:

| Repo | Folder | Commit | GitHub |
|---|---|---|---|
{{CODE_TABLE}}

What you must not do:
- edit, build or run anything inside those folders or the reviewers' scratch folders;
- run git commands that change state;
- touch a database in any way;
- delete files anywhere.

Your own folder is `{{A}}/scratch/checker/`:
- Make runnable copies there with `bash ~/.claude/skills/code-audit/make-runnable-copy.sh {{A}} <repo> {{A}}/scratch/checker/<repo>`.
- Install a copy's packages inside that copy if you need to, from its lock file (for example `npm ci` or `dotnet restore`).
- To re-run a reviewer's repro, copy its files into your folder first.

If `{{A}}/open-issues-<repo>.txt` exists, use it to say which open issue covers a finding. Read the full body with `gh issue view <n> -R <owner>/<repo>` before saying an issue covers or misses something.

## For every finding

1. Open the cited lines. Check that the quote matches the code at the audited commit and the line numbers are right.
2. Run your check and read the output. Make sure it really shows the claim:
   - it calls the real code, not a copy that behaves differently;
   - it shows the wrong behavior, not something trivially true;
   - the "correct" result the reviewer names would really be correct.
3. Try to break the claim:
   - Is it prevented somewhere else, by a guard, a validator, a constraint or a framework default?
   - Is it a choice the project's rules make on purpose?
   - Is the severity inflated?
   - Does an open issue already cover it?
4. Give one verdict:
   - **CONFIRMED:** your run shows it and it breaks the intent.
   - **CONFIRMED-ADJUSTED:** real, but the severity, type, location or issue is wrong; give the correction.
   - **FALSE POSITIVE:** your run shows the code does not do what is claimed, or it is prevented elsewhere, a deliberate choice, or pure taste with no principle clearly broken.
   - **UNPROVEN:** you built a run but it could not show the claim either way. Show the run you tried.

## Output

Write `{{A}}/verdicts/verify.md`:

1. **Header:** your exact model ID, the number of findings checked (it must equal the total), and the count per verdict.
2. **Verdict table, one row per finding ID, in ID order:**

   `| ID | Verdict | Final type | Final severity | Repo | Open issue | Same problem as | Command run | One-line reason |`

   - "Same problem as" lists the other IDs that report the same root cause, or `—`.
   - Do not use `|` inside cells.
3. **Evidence:** a `## Evidence` heading, then one section per ID with the command(s) you ran, the output (trimmed), and why it supports the verdict. For a FALSE POSITIVE, show what disproves it.

Write the file early and keep it updated, so a stopped run still leaves your work.

When done, reply with only:
- the file path;
- the number of findings checked against the total;
- the count per verdict;
- the five most important confirmed findings.
