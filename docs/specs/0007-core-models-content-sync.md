---
job: "0007"
title: Core models, migrations and content:sync (Marco 0, step 2)
size: M
---

# Core models, migrations and `content:sync`

## Problem
The intent asks for the next single step of the plan. In `docs/roadmap.md`, the first Marco 0 bullet is done and the next one is "Models and migrations (§4), `content:sync`, sources". "§4" is the **Domain model** section of `docs/architecture.md` (section 4 of the original `PLAN.md`).

Today the app has no tables (`db/schema.rb` is at version 0), no models besides `ApplicationRecord`, no `content/` folder and no `content:sync` task. Every later step needs this foundation: the territories import (next bullet) needs `Territory`, the importers (Marco 1) write `Observation` rows for an `Indicator`, and pages read indicator metadata that ADR 0005 says comes from YAML/Markdown files in `content/`, copied into the DB.

This step creates the core tables and models, the `content:sync` rake task, and the real content for the four official sources (ADR 0004). It adds no pages and imports no data.

## Scope
**In scope**
- Migrations and models for `Section`, `Source`, `Indicator`, `Territory` and `Observation`, with the columns listed in `docs/architecture.md` § Domain model, plus `indicators.event_tags` (see Data / migration impact).
- Model validations and DB constraints named in the ACs (unique keys, allowed values, IBGE code formats).
- `bin/rails content:sync`: loads `content/secoes.yml`, `content/fontes/*.yml` and `content/indicadores/*.yml` (+ the `.md` with the same name) into the DB. Idempotent, all-or-nothing.
- Real content files: `content/secoes.yml` (3 sections) and `content/fontes/{bcb,ibge,tesouro,pdet}.yml` (the "sources" of the roadmap bullet).
- Docs that travel with the change: tick the bullet in `docs/roadmap.md`; in `docs/architecture.md` add `secoes.yml` to the content layout, `event_tags` to `Indicator`, the `(level, ibge_code)` key to `Territory`, and a reference table of the YAML keys (below); add this spec as `docs/specs/0007-core-models-content-sync.md`.

**Out of scope**
- `ImportRun`, `BaseImporter`, `BrNumberParser`, Solid Queue, Mission Control (roadmap Marco 0 bullet 4).
- Loading territories from IBGE Localidades, and how territory slugs are generated (bullet 3). This step only creates the `territories` table and model.
- `Event` and `PresidentialTerm` (pending Open question 1).
- Any `content/indicadores/*` files for real indicators. Series codes must be checked against the source when each importer is built (Marco 1+). Tests use fixture content.
- Checking that `importer` names an existing class (there are no importers yet).
- Checking that the `.md` has the four explainer headings of ADR 0012. That belongs with the indicator page (Marco 1).
- Running `content:sync` from a Kamal hook (deploy is bullet 5).
- Normalising 6-digit municipality codes (an importer concern). The model only rejects codes that aren't 7 digits.
- Any page, route or UI copy. Any `docs/sources/*.md` notes about APIs (written with each importer).
- `pg_search`, `RealValueConverter`, derived indicators.

## Acceptance criteria
Tests that exercise `content:sync` on fixture data point it at a content root under `test/fixtures/files/content/`. By default the task reads `Rails.root.join("content")`. The plan picks how the root is passed (task argument, env var, or a public `ContentSync`-style class that the task calls), but it must be a public interface.

- **AC-1**: Given an indicator, a territory and an `Observation` with `breakdown: "total"` and `period_start: 2024-01-01`, inserting a second observation with the same indicator, territory, breakdown and `period_start` raises `ActiveRecord::RecordNotUnique` (enforced by a unique index, even when model validations are skipped, e.g. by `insert_all`). An observation with the same key but `breakdown: "cnae:C"` saves. An observation created without a breakdown has `breakdown == "total"`.
- **AC-2**: An `Observation` saved with `value: BigDecimal("12345678901234.123456")` reads back exactly equal to that value (column `decimal(20,6)`).
- **AC-3**: A `Territory` with `level: "municipio"` is invalid with `ibge_code: "330455"` (6 digits) or `"33045570"` (8 digits), and valid with `"3304557"`. A territory with `level: "uf"` is valid with `ibge_code: "33"` and invalid with `"3304557"`. A `level` outside `pais`, `regiao`, `uf`, `municipio` is invalid.
- **AC-4**: `Territory` uniqueness is per level: a `regiao` with `ibge_code: "1"` and a `pais` with `ibge_code: "1"` can both exist, but a second `municipio` with `ibge_code: "3304557"` is invalid and is rejected by a unique index on `(level, ibge_code)`.
- **AC-5**: After `content:sync` on the repo's own `content/`, there are exactly 3 sections. `Section.order(:position).pluck(:slug, :name)` is `[["macro", "Macro nacional"], ["regional", "Regional"], ["fiscal", "Fiscal dos estados"]]`.
- **AC-6**: After `content:sync` on the repo's own `content/`, `Source.order(:slug).pluck(:slug)` is `["bcb", "ibge", "pdet", "tesouro"]`. Every source has a non-blank `name`, `organization` and an `https://` `url`, and `Source.find_by(slug: "bcb").organization` is `"Banco Central do Brasil"`.
- **AC-7**: Given the fixture `indicadores/selic.yml` (the example from `docs/architecture.md`, plus `publicado: true`) and `indicadores/selic.md`, after `content:sync` the indicator `selic` has: `name` `"Taxa Selic (meta)"`, section `macro`, source `bcb`, `unit` `"% a.a."`, `frequency` `"diaria"`, `monetary` `false`, `territorial_levels` `["pais"]`, `event_tags` `["juros", "inflacao"]`, `importer_class` `"Bcb::SgsImporter"`, `importer_config` `{"serie" => 432}`, `published` `true`, and `body_md` equal to the content of `selic.md`.
- **AC-8**: Running `content:sync` twice on the same content leaves the `Section`, `Source` and `Indicator` counts and record ids unchanged. If the `nome` in `selic.yml` changes between runs, the same `selic` record (same id) gets the new `name`. A `last_imported_at` set on the indicator before the second run keeps its value.
- **AC-9**: If any content file is invalid, `content:sync` fails with a message that names the file (e.g. `indicadores/ruim.yml`) and the offending key, the rake task exits non-zero, and the DB is unchanged: no rows created, and values from the previous sync kept. Cases to cover: `fonte: xyz` (no such source), `frequencia: quinzenal` (not an allowed value), and a `slug` that doesn't match the file name.
- **AC-10**: Given an indicator `selic` synced earlier, with one observation, when `selic.yml` is no longer in the content folder, `content:sync` sets `selic.published` to `false` and keeps the indicator and its observation. Sections and sources missing from the content folder are not deleted or changed.

## UX notes
No pages change. The rake task prints one summary line per type, e.g. `content:sync: 3 seções, 4 fontes, 0 indicadores (0 despublicados)`, or the error from AC-9. The wording is a suggestion; tests check counts and the exit status, not the wording.

**Content file keys** (Portuguese keys, as in the `docs/architecture.md` example; English columns):

| File / key | Column | Rule |
|---|---|---|
| `secoes.yml`: list of `slug`, `nome`, `descricao`, `posicao` | `sections.slug/name/description/position` | slug, nome, posicao required |
| `fontes/<slug>.yml`: `slug`, `nome`, `organizacao`, `url`, `licenca`, `notas` | `sources.slug/name/organization/url/license/notes` | slug (= file name), nome, organizacao, url required |
| `indicadores/<slug>.yml`: `slug` | `slug` | required, = file name |
| `nome` / `nome_curto` | `name` / `short_name` | nome required; nome_curto defaults to nome |
| `secao` / `fonte` | `section_id` / `source_id` | required; slug of an existing section / source |
| `unidade` / `rotulo_unidade` | `unit` / `unit_label` | unidade required (short display, e.g. `"% a.a."`); rotulo optional (long label) |
| `casas_decimais` | `decimals` | optional, integer ≥ 0, default 2 |
| `frequencia` | `frequency` | required: `diaria`, `semanal`, `mensal`, `trimestral`, `anual` |
| `monetario` | `monetary` | required boolean |
| `niveis` | `territorial_levels` | required, non-empty subset of `pais`, `regiao`, `uf`, `municipio` |
| `maior_melhor` | `higher_is_better` | optional `true` / `false` / absent (null) |
| `linhas_referencia`, `desagregacoes` | `reference_lines`, `breakdowns` (jsonb) | optional, stored as given |
| `eventos_tags` | `event_tags` (string array) | optional, default `[]` |
| `importer`, `importer_config` | `importer_class`, `importer_config` (jsonb) | optional |
| `resumo` | `summary` | optional |
| `publicado` | `published` | optional, default `false` |
| `indicadores/<slug>.md` | `body_md` | optional; whole file, unchanged |

Section names and descriptions (pt-BR): `macro` "Macro nacional", `regional` "Regional", `fiscal` "Fiscal dos estados", taken from the Marco names in the roadmap and the headings in `docs/indicators.md`. Descriptions are one sentence each, written by the implementer.

Source files: `bcb` Banco Central do Brasil, `ibge` Instituto Brasileiro de Geografia e Estatística, `tesouro` Tesouro Nacional, `pdet` Ministério do Trabalho e Emprego (PDET), using the names in `docs/glossary.md`. `url` is the organization's official public data page. `licenca` must be copied from the source's official terms page, with that page cited in the file's `notas`. If the terms can't be found, leave `licenca` empty rather than guess (see Risks).

## Data / migration impact
New tables, all empty except what `content:sync` writes. No existing data (the schema is at version 0).
- `sections`: slug (unique), name, description, position.
- `sources`: slug (unique), name, organization, url, license, notes.
- `indicators`: the columns in architecture § Domain model, **plus `event_tags` (string array, default `[]`)**. That key is in the architecture's own `selic.yml` example but missing from the column list. `slug` unique; `section_id` and `source_id` not null, with foreign keys. `territorial_levels` is a string array. `reference_lines`, `breakdowns` and `importer_config` are jsonb. `published` is not null, default false.
- `territories`: ibge_code, name, slug, level, parent_id (self FK, nullable), uf_sigla. Unique `(level, ibge_code)` and `(level, slug)`. The architecture says "ibge_code [7-digit]", but that only holds for municipalities: IBGE uses 2 digits for UFs and 1 for regions, and Região Norte and Brasil would collide on `"1"` under a global unique key.
- `observations`: as in the architecture. `value` is `decimal(20,6)`, `breakdown` is not null with default `"total"`. Unique `(indicator_id, territory_id, breakdown, period_start)`. FKs to indicators and territories, with deletes restricted so that removing an indicator never silently drops data. `status` is one of `final`, `preliminar`, `revisado`. Only nominal values (ADR 0010); no deflated column.
- Timestamps on all tables.

## Risks
- **Size**: 10 ACs is at the upper limit. If Open question 1 is answered "include", this becomes 12 ACs and size L. My recommendation keeps it M.
- **Source URLs and licences unverified**: I had no web access in this session, so I couldn't read the official terms pages of BCB, IBGE, Tesouro or PDET. The implementer must verify `url` and `licenca` against the official sites and cite them, or leave `licenca` empty. AC-6 deliberately checks only slugs, names and the `https://` scheme.
- **Unpublish on removal (AC-10)** means a mistaken file deletion hides a page but loses no data. Deleting rows would cascade into observations; that's why AC-10 rejects it.
- **Frequency list**: Selic changes "per meeting" (`docs/indicators.md`) but is modelled as `diaria`, as in the architecture example. If a series needs another value, the list grows in that importer's PR.
- **Brasil's territory code** (SIDRA uses `1` at level n1) is left to the territories step. AC-4 only fixes that per-level codes can repeat across levels.

## Sources
- `docs/roadmap.md`, Marco 0, bullet 2 (the step), bullets 3–5 (what's deferred).
- `docs/architecture.md`: Domain model (columns, Observation unique key), Content layout (`fontes/`, `indicadores/`, the `selic.yml` example, "`content:sync` loads the files into the DB"), Import architecture (`ImportRun` belongs with importers).
- `docs/adr/0003-territories.md` (Brasil + 27 UFs + 5,570 municipalities), `0004-data-sources.md` (the four official sources), `0005-editorial-content.md` (YAML + Markdown copied into the DB, no admin UI), `0010-prices.md` (nominal only), `0012-explainers.md` (explainer sections in the `.md`).
- `docs/glossary.md`: organization names; territory terms (UF, Município 7-digit code, Região).
- `docs/indicators.md` and `docs/roadmap.md`: section names ("Macro nacional", "Fiscal dos estados", "Regional").
- `CLAUDE.md`: idempotent `upsert_all` imports, 7-digit municipality key, no hand-edited schema.
- Repo state checked: `db/schema.rb` (version 0, no tables), `app/models/` (only `ApplicationRecord`), no `content/` folder, `lib/tasks/` empty, `Gemfile` (no content-related gems yet; YAML is in the stdlib).
- No external sources could be fetched (web tools were denied in this session).

## Open questions
None. Q1 resolved: (a), `Event`/`PresidentialTerm` deferred to Marco 1.
