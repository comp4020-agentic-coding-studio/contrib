# COMP4020 contrib

Claude Code skills **contributed by students** in
[COMP4020/COMP8020 Agentic Coding Studio](https://comp.anu.edu.au/courses/comp4020-agentic-coding-studio/)
at the ANU. If you build a skill you keep reaching for, send it here and the
rest of the cohort gets it too.

## There are no marks in this repo

Contributing here is worth **nothing** toward your grade, and not contributing
costs you nothing. It isn't part of any assignment, it isn't crit contribution,
and no marker will ever look at it. The course's marks are set out on the
[assessment page](https://comp.anu.edu.au/courses/comp4020-agentic-coding-studio/topics/assessment/),
and this repo appears nowhere on it.

It exists because a skill that saved you an hour will probably save someone else
an hour, and there's no reason for twenty people to write the same one. That's
the whole pitch.

## This is not the course plugin

Two marketplaces, different jobs:

| Repo                                                             | What's in it                                            | Who maintains it |
| ---------------------------------------------------------------- | ------------------------------------------------------- | ---------------- |
| [`core`](https://github.com/comp4020-agentic-coding-studio/core) | the official course skills --- setup, budget, deadlines | teaching team    |
| `contrib` (this repo)                                            | whatever the cohort built and wanted to share           | students, via PR |

You want `core` for course admin and setup; install it first. This one is
optional, and it will be empty until someone contributes something.

## Install

From any Claude Code session:

```
/plugin marketplace add comp4020-agentic-coding-studio/contrib
/plugin install contrib@comp4020-contrib
```

Or from the shell:

```sh
claude plugin marketplace add comp4020-agentic-coding-studio/contrib
claude plugin install contrib@comp4020-contrib
```

To pick up new skills later:
`claude plugin marketplace update comp4020-contrib`.

Skills here are reviewed before merging, but they're written by your peers
rather than the teaching team. Read one before you trust it --- which is good
practice for any skill you didn't write, and is quietly the point.

## Contributing

Open a pull request adding one directory under `comp4020-contrib/skills/`. The
bar, the review process and the rules about what a skill may do are in
[CONTRIBUTING.md](./CONTRIBUTING.md). Read it first --- it's short.

Every PR is reviewed by the convenor before it merges. Expect it to take a few
days, and expect comments.

## Licence

[MIT](./LICENSE). By opening a pull request you agree to licence your
contribution under it, which means anyone --- including you, after the course
ends --- can reuse it freely.
