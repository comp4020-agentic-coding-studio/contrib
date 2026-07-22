# Contributing a skill

One skill per pull request, one directory per skill. Everything is reviewed by
the convenor before it merges.

## Before you start

**There are no marks here.** Nothing you do in this repo affects your grade, in
either direction. Contribute because you built something useful, not because you
think it counts. It doesn't.

**Contribute your own work.** The skill has to be yours, or clearly credited to
whoever wrote it. Do not paste in a skill you found online and present it as
yours --- link it in the description instead, or contribute a wrapper that says
where the idea came from. The academic-integrity rule that governs your
prototypes is the same rule here: building on someone else's work is fine, and
presenting it as your own is not.

**Your name will be on it.** Contributions are public and attributed via the git
history and `CONTRIBUTORS.md`. That's the recognition, and it's also the point:
a skill nobody will put their name to isn't one anybody should install.

## The shape of a skill

Add exactly one directory under `comp4020-contrib/skills/`:

```
comp4020-contrib/skills/<skill-name>/SKILL.md
```

`SKILL.md` needs YAML frontmatter with two fields:

```markdown
---
name: pick-a-name
description:
  What it does, and when Claude should reach for it. Write the trigger
  conditions explicitly --- "use when the user asks X, or mentions Y" ---
  because this text is how the model decides whether to load your skill at all.
---

# Pick a name

Then the skill body: what to do, in the imperative, addressed to the agent.
```

Rules the CI check enforces, so you may as well get them right first:

- the directory name, the `name:` field, and the first `# ` heading in the body
  should agree — the heading can be title case (`# Pick a name`), CI compares it
  slugified against the directory name
- `name:` is lowercase, hyphenated, no spaces
- `description:` is non-empty and says **when to use the skill**, not just what
  it does
- the JSON manifests still parse

Look at the skills in
[`core`](https://github.com/comp4020-agentic-coding-studio/core) for the house
style: numbered phases, imperative voice, an explicit hand-off section, and a
refusal to invent facts it can't check.

## What a skill may not do

These get a PR closed, not a review comment:

- **no secrets.** No API keys, tokens, or credentials, yours or anyone's. Not in
  the skill, not in an example, not in a test fixture. If you leak one, rotate
  it.
- **nothing destructive by default.** A skill that deletes, force-pushes,
  rewrites history, or spends money must ask first, every time. Assume it will
  run in someone's real repo, because it will.
- **no scraping the course infrastructure.** Read the public course site and its
  `/api/` endpoints all you like. Don't hit strproxy with anything but your own
  key, don't automate Canvas or Ed, and don't build anything that touches
  another student's repo.
- **nothing that games assessment.** No skill that submits for you, flips your
  repo public on a timer, writes your reflection, or games a check rather than
  satisfying it. A skill that helps you _understand_ a check is welcome; one
  that makes a red check green without changing the underlying truth is not.
- **no personal data.** Not yours, not your pod's, not a tutor's.

## What gets merged

The bar is "would a classmate be glad this existed, and can they read it in two
minutes". Concretely:

- it does one thing, and the description says when to use it
- it works when a fresh agent runs it with no context from you
- it fails honestly --- says what it couldn't verify instead of guessing
- it doesn't duplicate a `core` skill. Improving one of those is a PR against
  `core` instead, and very welcome

Expect review comments. Expect to be asked to narrow the scope. A skill that
tries to do four things gets sent back to be one skill that does one.

## Opening the PR

1. Fork this repo, branch, add your directory.
2. Run the check locally if you like: `python3 .github/validate.py`
3. Open the PR. Fill in the template --- especially "what does this do that
   nothing else does".
4. Add yourself to `CONTRIBUTORS.md` in the same PR.

The convenor reviews. Merged skills reach everyone who has the plugin installed
the next time they run `claude plugin marketplace update comp4020-contrib`.
