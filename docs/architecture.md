# Architecture

How Painel Brasil is built. The product decisions behind it are in [adr/](adr/), and the vocabulary is in [glossary.md](glossary.md).

## Tech stack

| Concern | Choice |
|---|---|
| Framework | Rails 8.1 with defaults: Propshaft, importmap, Hotwire |
| DB | PostgreSQL 17+ |
| Jobs | Solid Queue + `config/recurring.yml`, Mission Control – Jobs |
| Cache | Solid Cache + HTTP caching (`fresh_when`) + Cloudflare |
| CSS | Tailwind (`tailwindcss-rails`) |
| Charts / maps | Apache ECharts via Stimulus controllers. TopoJSON from IBGE malhas, simplified with mapshaper. |
| HTTP | `faraday` + `faraday-retry` |
| Files | `csv` (streaming), `roo` (xlsx), `p7zip` in the Docker image (for CAGED) |
| Content | YAML + Markdown (`commonmarker`) in `content/` |
| i18n | `rails-i18n`, `default_locale: :"pt-BR"`, `time_zone: "Brasilia"` |
| Search | `pg_search` (municipalities, indicators) |
| Tests | Minitest + `webmock` + `vcr`. Small sample files as fixtures. |
| Quality | `rubocop-rails-omakase`, `brakeman`, `bundler-audit`, GitHub Actions |
| Deploy | Kamal 2 → Hetzner VPS (CX22/CPX21), Thruster, Cloudflare. Backups to R2. |
| Analytics | Plausible or Umami (no cookies, LGPD-friendly) |

## Domain model

```
Section          (slug, name, description, position)
                   macro | regional | fiscal

Source           (slug, name, organization, url, license, notes)

Indicator        (slug, name, short_name, section_id, source_id,
                  unit, unit_label, decimals, frequency,
                  territorial_levels [array], monetary [bool],
                  higher_is_better [bool|null], reference_lines [jsonb],
                  breakdowns [jsonb], importer_class, importer_config [jsonb],
                  event_tags [array], summary, body_md,
                  last_imported_at, published)

Territory        (ibge_code [7 digits municipio, 2 uf, 1 regiao/pais], name, slug,
                  level [pais|regiao|uf|municipio], parent_id, uf_sigla)
                  UNIQUE (level, ibge_code), UNIQUE (level, slug)

Observation      (indicator_id, territory_id, period_start [date],
                  period_label, breakdown ["total" | "cnae:C" | "poder:executivo"],
                  value [decimal(20,6)], value_text [for CAPAG],
                  status [final|preliminar|revisado], imported_at)
                  UNIQUE (indicator_id, territory_id, breakdown, period_start)

Event            (slug, title, description, starts_on, ends_on,
                  scope [nacional|uf], territory_id, tags [array])

PresidentialTerm (name, party, starts_on, ends_on)

ImportRun        (indicator_id/source_id, started_at, finished_at, status
                  [ok|warning|failed], rows_upserted, error_message, log)
```

- **Only nominal values are stored.** `RealValueConverter` adjusts monetary series by the IPCA index (SIDRA 1737) to the latest available month when the page is shown.
- Derived indicators (per capita, net balance per 1,000 jobs) are computed **after import into their own observations**, so they can be ranked and mapped.
- `upsert_all` on the unique key keeps imports idempotent, and revisions simply overwrite earlier values.

## Content layout (`content/`)

```
content/
  secoes.yml         # the three sections: macro, regional, fiscal
  fontes/
    bcb.yml  ibge.yml  tesouro.yml  pdet.yml
  indicadores/
    selic.yml        # metadata + importer config
    selic.md         # ## O que é / ## Como ler / ## Por que importa / ## Limitações
    despesa-pessoal-rcl.yml
    despesa-pessoal-rcl.md
    ...
  eventos.yml        # Plano Real, crises, COVID, state fiscal crises...
  mandatos.yml       # presidential terms
  referencias/       # (later) papers/books linked to indicators by slug
```

Example `content/indicadores/selic.yml`:
```yaml
slug: selic
nome: Taxa Selic (meta)
secao: macro
fonte: bcb
unidade: "% a.a."
frequencia: diaria
monetario: false
niveis: [pais]
eventos_tags: [juros, inflacao]
importer: Bcb::SgsImporter
importer_config:
  serie: 432
```

`bin/rails content:sync` loads the files into the DB (`ContentSync`, `app/services/content_sync.rb`). It runs on deploy (Kamal hook) and locally; `bin/rails "content:sync[path]"` reads another content root.

- Records are matched by `slug`, so ids are stable. Every mapped key is written on each run: a key removed from a file, or left empty, goes back to its default.
- All-or-nothing: an invalid file aborts the run (exit status 1) with a message naming the file and the key, and nothing changes. A content root without `secoes.yml` (wrong path, `content/` missing) is invalid too, so it can't unpublish every indicator.
- An indicator whose file is removed is unpublished (`published: false`), never deleted, so its observations stay. Sections and sources are never deleted.
- `last_imported_at` belongs to the importers and is never written by the sync.

Content file keys (Portuguese keys, English columns):

| File / key | Column | Rule |
|---|---|---|
| `secoes.yml`: list of `slug`, `nome`, `descricao`, `posicao` | `sections.slug/name/description/position` | slug, nome, posicao required |
| `fontes/<slug>.yml`: `slug`, `nome`, `organizacao`, `url`, `licenca`, `notas` | `sources.slug/name/organization/url/license/notes` | slug (= file name), nome, organizacao, url (`https://`) required |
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

Unknown keys are ignored.

## Import architecture

```
app/importers/
  base_importer.rb                 # fetch → parse → normalize → upsert → sanity checks → ImportRun
  br_number_parser.rb              # "1.234,56", "-", "..", "X", Latin-1
  ibge/localidades_importer.rb     # territories
  ibge/malhas_importer.rb          # GeoJSON → mapshaper → TopoJSON (public/geo/)
  ibge/sidra_importer.rb           # generic, config-driven
  bcb/sgs_importer.rb              # generic, config-driven
  bcb/focus_importer.rb
  tesouro/siconfi_importer.rb      # RREO/RGF annexes → selected line items
  tesouro/capag_importer.rb
  pdet/caged_importer.rb           # 7z → stream CSV → aggregate Mun × CNAE × month
  pdet/caged_estoque_importer.rb
app/services/
  derived_indicators.rb            # per capita, per 1,000 jobs, etc.
  real_value_converter.rb
```

- Raw downloads are archived (`storage/raw/<source>/<yyyy-mm-dd>/`, copied to R2) for reproducibility.
- Sanity checks: the row count doesn't fall sharply, values stay in plausible ranges, no future dates. If a check fails, the run is marked `warning` and the existing data is kept.
- Recurring schedule: BCB daily, SIDRA weekly, SICONFI weekly, CAGED monthly (re-importing the last 12 months).
- Rake: `import:indicator[slug]`, `import:section[fiscal]`, `import:all`, `geo:build`.

**Known traps**
- CAGED: Latin-1, `;` separators, separate files for late declarations ("fora do prazo"). Pre-2020 data is **not** comparable and is not shown in v1.
- SICONFI: late or revised filings. The legislative and judicial branches report separately (use the Executive branch for personnel limits). Line-item names vary across years. Pages show "dados declarados pelo estado".
- IBGE municipality codes: always 7 digits. Normalize 6-digit codes from other sources.
- Municipal PIB has a ~2-year lag. Show the reference year clearly.

## Bootstrap commands

The commands the project started from (kept for reference):

```bash
rails new . --name=painel_brasil --database=postgresql --css=tailwind
bundle add rails-i18n faraday faraday-retry roo commonmarker pg_search pagy mission_control-jobs
bundle add --group=test webmock vcr
```
