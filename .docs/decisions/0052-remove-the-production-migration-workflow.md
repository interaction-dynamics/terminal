# Remove the production migration workflow

## Context and Problem Statement

ADR 0040 added `Migrate Production Database`, which applies the Drizzle migrations to production on every merge into `master` that touches them, and ADR 0049 locked its `production-database` environment to `master`.
Both came from the Ship it boilerplate.
Zeph does not need a database: the website has no production database, the Vercel project has no `DATABASE_URL`, and the `production-database` environment has no secret.
The first push that touched the migrations (#3) therefore failed with an empty database URL, and GitHub shows `production-database` as a failed deployment.
Every later change to the migrations would fail the same way.
What should happen to the workflow when the project has no database?

## Considered Options

- Remove the workflow
- Skip the migration with a warning when `DATABASE_URL` is not set
- Keep failing until the secret is set (ADR 0040)
- Create a production database and set the secret

## Decision Outcome

Chosen option: "Remove the workflow", because Thibault decided Zeph does not need a database (2026-12-05), so a workflow that migrates one only adds a check that can never do anything useful.

- `.github/workflows/migrate-production.yml` is deleted.
  Restore it from git history, with the setup described in ADR 0040 and ADR 0049, if the website ever needs a database.
- This supersedes ADR 0040 for this project; ADR 0049 no longer applies while the workflow is gone.
- The boilerplate's database adapter, migrations and the features that use them (sign-in, dashboard, admin, checkout) were removed in a separate change ([ADR 0053](0053-remove-the-database-and-accounts.md)).

Skipping with a warning was rejected because it keeps a workflow, an environment and documentation for a database that will not exist.
Keeping the failure was rejected because a red run on every migration change trains people to ignore the check.
Creating a database was rejected because nothing Zeph needs uses it.

### Consequences

- Good, because `master` no longer gets failed `production-database` deployments.
- Good, because there is no production database secret to protect.
- Bad, because a migration merged into `master` is applied nowhere; if a database is added later, the workflow must be restored first.
