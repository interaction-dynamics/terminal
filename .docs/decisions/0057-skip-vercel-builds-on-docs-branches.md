# Skip Vercel builds on docs branches

## Context and Problem Statement

Every pull request gets a Vercel preview deployment, including documentation-only pull requests.
Those previews show nothing a reviewer needs: the change is in Markdown files the app does not render.
They still cost build minutes, queue behind real previews and add a deployment check and comment to the pull request.
Branch names follow `<type>/<short-slug>`, so a documentation pull request is on a `docs/…` branch.

## Considered Options

- An `ignoreCommand` in `apps/web/vercel.json` that skips the build when the branch starts with `docs/`
- The same command as the Ignored Build Step in the Vercel project's settings only
- Skip on commit messages that start with `docs`
- Keep building every branch

## Decision Outcome

Chosen option: "An `ignoreCommand` in `apps/web/vercel.json`", because it lives in the repository, is reviewed like any other change, and matches the ship-it boilerplate.
The Vercel project already had the same command as its Ignored Build Step setting; the file now carries it and overrides that setting.

The command reads `VERCEL_GIT_COMMIT_REF`: exit code `0` skips the build, `1` builds.
It matches the branch, not the commit message, so a `docs:` commit pushed to a `feat/…` branch still gets its preview, and `master` always deploys to production.

### Consequences

- Good, because documentation pull requests no longer spend build minutes or wait on a preview.
- Good, because the rule is one line in the repository, easy to change or remove.
- Bad, because a `docs/…` branch that also changes app code gets no preview; rename the branch to the right type to get one.
- Bad, because `vercel.json` overrides the project setting, so changing the rule in the Vercel dashboard has no effect.
