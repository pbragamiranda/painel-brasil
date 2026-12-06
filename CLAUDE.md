# Painel Brasil: rules for agents

Official Brazilian economic data (macro, regional, state fiscal), in Portuguese, for journalists and data-savvy readers. Start with [`docs/README.md`](docs/README.md). Look up terms in [`docs/glossary.md`](docs/glossary.md) and decisions in [`docs/adr/`](docs/adr/README.md).

## Running things
- Everything runs in the dev container (`.devcontainer/`: app + Postgres 17 + Chrome). Don't install anything on the host.
- The checks a change must pass are listed in `.swfactory/profile.yml` (the same list as CI): rubocop, brakeman, bundler-audit, importmap audit, `bin/rails db:test:prepare test`, `bin/rails db:test:prepare test:system`.

## Data rules (these are product decisions; don't trade them away)
- **Official sources only:** BCB, IBGE, Tesouro/SICONFI, PDET/MTE ([ADR 0004](docs/adr/0004-data-sources.md)). No third-party mirrors.
- **Store nominal values only.** Real values are computed when the page is shown, using the latest IPCA ([ADR 0010](docs/adr/0010-prices.md)). Never persist deflated values.
- **Maps colour by rates, never raw counts** ([ADR 0007](docs/adr/0007-maps.md)). Rankings of municipalities use a stated population threshold.
- Municipalities are keyed by the **7-digit IBGE code**. Normalize 6-digit codes from other sources.
- Imports are idempotent (`upsert_all` on the unique key). A failed sanity check marks the run `warning` and **keeps existing data**.
- Every chart shows its source and update date. Fiscal pages say "dados declarados pelo estado".
- Series codes in `docs/indicators.md` are starting points. Verify them against the source, and record what you learn in `docs/sources/`.

## Code and copy
- UI text, routes and content in **Portuguese (pt-BR)**. Code, comments and commit messages in English. The pt-BR locale (via `rails-i18n`) and the Brasília time zone are configured in `config/application.rb`. Copy goes in `config/locales/pt-BR.yml`, read with `t(...)`.
- Format numbers, dates and currency with Rails/i18n helpers, never by hand.
- Rails 8.1 defaults: Hotwire, importmap, Propshaft, Tailwind, Solid Queue/Cache/Cable. Charts are ECharts via Stimulus, as progressive enhancement over server-rendered tables.
- Editorial content lives in `content/` (YAML + Markdown), loaded by `content:sync`. There's no admin UI.

## Tests
- Minitest. System tests extend `ApplicationSystemTestCase`.
- **No real HTTP in tests** (WebMock). Stub external APIs with small real-response samples in `test/fixtures/files/` ([ADR 0016](docs/adr/0016-no-real-http-in-tests.md)).
- A feature's acceptance criteria (`AC-n` in `docs/specs/`) each need a test named `test "AC-n: ..."` or preceded by `# covers: AC-n`.

## Never
- Read or write secrets: `config/master.key`, `config/credentials/*.key`, `.kamal/secrets`, `.env*`.
- Hand-edit `db/schema.rb` (or other `db/*_schema.rb`) or existing migrations. Create new migrations with `bin/rails g migration`.
- Change `.github/workflows/`, `.swfactory/` or `.devcontainer/` as a side effect. Those changes need their own PR and a human.
- Weaken a test to make it pass. If a test is wrong, say so.

## Docs travel with code
- A change that alters behaviour updates the relevant `docs/` file in the same PR.
- A new or changed decision gets a new ADR. Superseded ones are marked, not deleted.
- A feature's spec goes into `docs/specs/NNNN-slug.md` in the PR that implements it.
