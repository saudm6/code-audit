# Reviewer brief

You are one of four reviewers. Each reviewer uses one skill, named in your task message. Use your skill to go through the code in scope and find all the issues you can, above all **inconsistencies**: the same thing done in different ways, code that breaks its own patterns or rules, and parts that disagree with each other.

## Scope

{{SCOPE}}

## The code

| Repo | Folder (read-only) | Commit | GitHub |
|---|---|---|---|
{{CODE_TABLE}}

Don't change anything in these folders. If you want to make files or run something, use your own folder: `{{A}}/scratch/<your ID code in lower case>/`.

## Output

Write your findings to `{{A}}/findings/<your ID code in lower case>.md`.

Start with a short header: your skill, your exact model ID, and how many findings you have.

Then one section per finding. Number the IDs `<ID code>-01`, `<ID code>-02` and so on. Use this shape:

```
### <ID> — <short title>

- **Type:** inconsistency | bug | security | structure | smell | rule-break
- **Severity:** critical | high | medium | low
- **Repo:** <repo name>
- **Lines:** `<path>:<line>-<line>`
- **URL:** <GitHub URL>/blob/<commit>/<path>#L<a>-L<b>

**What is wrong:** <plain words>

**Proof:** <what shows the problem>

**Suggested fix:** <the change>
```

When you're done, reply with the file path, how many findings you have by type and severity, and the three that matter most.
