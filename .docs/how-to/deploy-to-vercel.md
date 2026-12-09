# Deploy to Vercel

This page sets up a new deployment from the command line: a Vercel project with its environment variables and domain, and, once a feature sends email, a Resend sending domain with a scoped API key.
The website has no database and no accounts ([ADR 0053](../decisions/0053-remove-the-database-and-accounts.md)), so a deployment needs no environment variable.
Every step can run from a coding agent in non-interactive mode.
Why these CLIs are the documented path is recorded in [ADR 0038](../decisions/0038-document-gh-vercel-and-resend-clis-for-agents.md).

The commands were checked with Vercel CLI 50.x, Resend CLI 2.x and GitHub CLI 2.x.
CLI flags change between major versions, so check `--help` when a command fails.

## Install and sign in

| CLI      | Install                 | Sign in                               | Used for                                                         |
| -------- | ----------------------- | ------------------------------------- | ---------------------------------------------------------------- |
| `gh`     | `brew install gh`       | `gh auth login`                       | Pull requests, CI runs and logs (`.agents/rules/pr-watching.md`) |
| `vercel` | `bun add -g vercel`     | `vercel login`                        | Link the project, environment variables, domains, deploys        |
| `resend` | `bun add -g resend-cli` | `resend login --web --profile <name>` | Sending domains, DNS records, scoped API keys                    |

The Resend CLI is the official one: the npm package is `resend-cli` (repository `resend/resend-cli`) and it installs a `resend` binary.
Do not install the `resend` npm package for this; that is the Node SDK the email adapter already depends on.

`resend login --web` opens a browser OAuth flow, works without a TTY and stores the key in the macOS Keychain (or the platform's secure store).
Use one profile per Resend account and select it with `-p <name>` or `RESEND_PROFILE`, for example set per repository with mise or direnv.
An exported `RESEND_API_KEY` overrides every profile, so unset it in the shell that runs the CLI.

## 1. Create and link the Vercel project

The Next.js app is in `apps/web`, so the Vercel project's **Root Directory** must be `apps/web`.
Create the project (`vercel project add <name>` or the dashboard), set its Root Directory in the project settings, then link the checkout.
From the CLI, the setting is one REST call:

```bash
echo '{"rootDirectory":"apps/web"}' > body.json
vercel api "/v9/projects/<project-id>?teamId=<team-id>" --method PATCH --input body.json
```

The framework preset comes from `apps/web/vercel.json` (`"framework": "nextjs"`).
Do not rely on auto-detection: a project created while the repository held no Next.js app gets the "Other" preset, which serves the build as static files and answers every route with `404 NOT_FOUND` even though `next build` succeeds.

Pick one way to link and stick to it:

- `vercel link --repo` at the repository root links the whole monorepo and writes `.vercel/repo.json`.
- `vercel link --project <name>` writes `.vercel/project.json` for a single project.

With `.vercel/repo.json` present, `vercel link --project` silently does nothing.
Delete `.vercel/` and link again if you need to switch.
`.vercel/` is gitignored.

## 2. Add the environment variables

Every variable is optional and validated at build time; see `apps/web/.env.local.example` and [Add an environment variable](./add-an-environment-variable.md).
The site builds and runs with none set; an unset vendor falls back to its blank adapter.
A deployment that sends email needs:

| Variable            | Production                | Preview                | Development |
| ------------------- | ------------------------- | ---------------------- | ----------- |
| `RESEND_API_KEY`    | Scoped key from step 4    | Scoped key from step 4 | Optional    |
| `RESEND_EMAIL_FROM` | `App <hello@example.com>` | Same                   | Optional    |

Add each variable per environment.
In non-interactive mode (agents are detected automatically), Preview needs an explicit empty Git branch argument, or the command fails with `git_branch_required`:

```bash
vercel env add RESEND_API_KEY production --value "$PROD_RESEND_API_KEY" --yes --sensitive
vercel env add RESEND_API_KEY preview "" --value "$PREVIEW_RESEND_API_KEY" --yes --sensitive
vercel env add RESEND_API_KEY development --value "$DEV_RESEND_API_KEY" --yes
```

`--sensitive` is refused for Development; Development variables must stay readable so `vercel env pull` can write them.
Read secrets into shell variables first rather than typing them on the command line, so they stay out of your shell history.

Pull the Development values into the app's local env file:

```bash
vercel env pull apps/web/.env.local
```

## 3. Add the domain

```bash
vercel domains add example.com <project-name>
```

If that returns `Project not found (404)` (seen with a `--repo` link), call the REST API through the CLI, which reuses its credentials:

```bash
echo '{"name":"example.com"}' > body.json
vercel api "/v10/projects/<project-id>/domains?teamId=<team-id>" --method POST --input body.json
```

The project and team IDs are in `.vercel/repo.json` or `.vercel/project.json`.
Then point the domain's DNS at Vercel as `vercel domains inspect example.com` describes.

## 4. Set up the Resend sending domain

Skip this step until a feature sends email.

Create the domain and read the DNS records it returns:

```bash
resend domains create --name example.com --region us-east-1 --json
```

Add the returned records at your DNS provider, then trigger verification and check its status:

```bash
resend domains verify <domain-id>
resend domains get <domain-id>
```

Create a send-only API key scoped to that domain for the app.
The token is shown once, and the JSON spans several lines, so parse it rather than grepping:

```bash
RESEND_API_KEY=$(resend api-keys create --name "<project>-production" \
  --permission sending_access --domain-id <domain-id> -q | jq -r .token)
```

Store it straight away with `vercel env add RESEND_API_KEY production --value "$RESEND_API_KEY" --yes --sensitive`, then `unset RESEND_API_KEY` so it does not override your Resend CLI profile.
Use a separate key per environment so one can be revoked without touching the others.

## 5. Skip previews of documentation branches

`apps/web/vercel.json` sets an `ignoreCommand` that skips the build on branches named `docs/…` ([ADR 0057](../decisions/0057-skip-vercel-builds-on-docs-branches.md)), so documentation pull requests get no preview deployment.
Every other branch, and `master`, builds as usual.
The file overrides the project's Ignored Build Step setting in the Vercel dashboard.

## 6. Deploy and check

Pushing to the production branch deploys through the Git integration; `vercel deploy --prod` deploys from the checkout.
Check the build with `vercel inspect <deployment-url> --logs`, then open the deployed site and check the home page renders, with its pricing and FAQ parts.

`gh pr checks` and `gh run view <run-id> --log-failed` show CI results for the pull request that triggered a preview.
