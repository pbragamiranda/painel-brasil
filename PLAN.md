# Painel Brasil — Project Plan

A Ruby on Rails site, in Portuguese, that collects **official Brazilian economic data**: national macroeconomic indicators, **regional economy** (states and municipalities) and **state public finances**. It presents them with historical context, plain-language explanations, maps and downloadable data.

> Environment: Ruby 4.0.10, Rails 8.1.4. Personal project, built continuously in free time, with no deadlines. Open source from day 1.

---

## 1. Decisions log

| # | Topic | Decision |
|---|---|---|
| 1 | Audience | **Journalists and data-savvy users.** Plain-language summaries so the general public can follow. |
| 2 | Scope | **Economia only**, focused on: (a) national macro, (b) **regional economy** by state and municipality, (c) **state fiscal data**. Historical context and explainers on everything. |
| 3 | Territories | Brasil + 27 UFs + **5,570 municipality pages** |
| 4 | Data sources | **Official sources only** (BCB, IBGE, Tesouro/SICONFI, PDET/MTE). No Base dos Dados or BigQuery. |
| 5 | Editorial content | **YAML and Markdown in the repo** (`content/`), copied into the DB on deploy. No admin UI. |
| 6 | Hosting | **Hetzner VPS + Kamal 2 + Thruster**, Cloudflare in front, nightly `pg_dump` and raw files to R2 or object storage |
| 7 | Maps | 27-state map → drill-down to that state's municipalities. Optional full municipal map. Table next to every map. **Color by rates, never raw counts.** |
| 8 | CAGED | **Direct monthly 7z download from PDET**, streamed and aggregated. Series starts **Jan 2020** (Novo CAGED). Last 12 months re-imported on every run. |
| 9 | Fiscal | 8 state indicators from **SICONFI** (RREO/RGF) + CAPAG, **from 2015**. States only in v1. |
| 10 | Prices | **Real/nominal switch, real by default.** DB stores nominal only. Adjusted with the latest IPCA when the page is shown. No switch for ratios or percentages. |
| 11 | History | Event markers from `content/eventos.yml`. Optional presidential-term band (**off by default**). Charts default to **Jul 1994 onward**, with the full series on request. |
| 12 | Explainers | Fixed sections per indicator: `O que é`, `Como ler`, `Por que importa`, `Limitações` |
| 13 | Open source | Public GitHub repo. **MIT** for code, **CC-BY 4.0** for derived CSVs (with credit to the original sources). "Ver o código" link on each indicator page. |
| 14 | Order of work | Marco 1 Macro → Marco 2 Fiscal dos estados → Marco 3 Municípios. Order only, no dates. |

**Deferred (after v1):** other themes (violência, educação, meio ambiente, social), municipal fiscal data, pre-2020 CAGED, RAIS, the public JSON API, the reading list of papers and books ("Para entender melhor"), embeddable charts, an English version.

---

## 2. v1 indicators

### Nacional (macro): BCB SGS + IBGE SIDRA
| Indicator | Source | Level | Frequency |
|---|---|---|---|
| PIB: quarterly growth rate, annual level | SIDRA (Contas Nacionais Trimestrais) | BR | quarterly |
| IBC-Br | SGS 24363 | BR | monthly |
| IPCA: monthly change, 12-month total, index | SGS 433 / SIDRA 1737 | BR | monthly |
| Selic meta | SGS 432 | BR | per meeting / daily |
| Câmbio USD/BRL (PTAX venda) | SGS 1 / PTAX Olinda | BR | daily |
| Taxa de desocupação | SIDRA (PNAD Contínua) | BR, UF | quarterly |
| Rendimento médio real | SIDRA (PNAD Contínua) | BR, UF | quarterly |
| Dívida bruta do governo geral (% PIB) | SGS | BR | monthly |
| Resultado primário do setor público consolidado | SGS | BR | monthly |
| Expectativas Focus vs. realizado (IPCA, Selic, PIB) | BCB Olinda – Expectativas | BR | weekly |

### Regional: IBGE + PDET
| Indicator | Source | Level | Frequency |
|---|---|---|---|
| População | SIDRA (estimates + Censo 2022) | UF, Mun | annual |
| PIB e PIB per capita | SIDRA (PIB dos Municípios / Contas Regionais) | UF, Mun | annual (~2-year lag) |
| CAGED: hires, dismissals, net balance | PDET Novo CAGED raw files | UF, Mun × CNAE section | monthly |
| CAGED: total formal jobs (estoque) | PDET monthly summary spreadsheets (**to verify**) | UF, Mun | monthly |
| CAGED: net balance per 1,000 jobs | derived | UF, Mun | monthly |

### Fiscal dos estados: SICONFI + Tesouro
| Indicator | Report | Notes |
|---|---|---|
| Receita Corrente Líquida (total and per capita) | RREO | basis for the LRF limits |
| Despesa com pessoal / RCL | RGF | reference lines at the LRF limits 46.55% / 49% / 60% (Executive branch) |
| Dívida Consolidada Líquida / RCL | RGF | reference line at the 200% limit |
| Resultado primário | RREO | |
| Investimento (% da despesa total) | RREO / DCA | |
| Déficit previdenciário (RPPS) | RREO | |
| Transferências federais (FPE) / receita total | RREO | |
| CAPAG rating (A–D) | Tesouro Nacional | categorical, not numeric |

All series codes and table numbers are **starting points to check** when building each importer.

---

## 3. Tech stack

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

---

## 4. Domain model

```
Section          (slug, name, description, position)
                   macro | regional | fiscal

Source           (slug, name, organization, url, license, notes)

Indicator        (slug, name, short_name, section_id, source_id,
                  unit, unit_label, decimals, frequency,
                  territorial_levels [array], monetary [bool],
                  higher_is_better [bool|null], reference_lines [jsonb],
                  breakdowns [jsonb], importer_class, importer_config [jsonb],
                  summary, body_md, last_imported_at, published)

Territory        (ibge_code [7-digit], name, slug, level [pais|regiao|uf|municipio],
                  parent_id, uf_sigla)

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

---

## 5. Content layout (`content/`)

```
content/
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

`bin/rails content:sync` loads the files into the DB. It runs on deploy (Kamal hook) and locally.

---

## 6. Import architecture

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

---

## 7. Site structure (pt-BR)

| Route | Page |
|---|---|
| `/` | **Início**: headline cards (PIB, IPCA, Selic, desemprego, câmbio, CAGED) with sparklines. Fiscal highlight of the states. |
| `/macro`, `/regional`, `/fiscal` | Section pages |
| `/indicadores/:slug` | **Indicador**: chart with events and real/nominal switch, map + table (if regional), ranking, explainer sections, source and update date, CSV download, "ver o código" |
| `/brasil`, `/estados/:uf`, `/municipios/:slug` | **Raio-X**: every available indicator for the territory, compared with the state and national figures |
| `/comparar` | Territories side by side |
| `/busca` | Indicators and municipalities |
| `/fontes`, `/metodologia`, `/sobre` | Sources and licenses, methodology, project |

**UI rules**
- Every chart shows "Fonte: X · Atualizado em dd/mm/aaaa". Real values show "em R$ de mmm/aaaa (IPCA)".
- Numbers use pt-BR formatting through Rails helpers, never by hand.
- Maps: sequential palettes for levels, diverging palettes relative to the national average. Color-blind safe.
- Rankings by municipality use a minimum population threshold, stated on the page.
- Tables are server-rendered (accessibility and SEO). Charts and maps are progressive enhancement.

---

## 8. Milestones (order of work, no dates)

### Marco 0: Fundação
- [ ] `rails new` (Postgres, Tailwind), pt-BR locale and time zone, layout, GitHub repo (MIT), CI
- [ ] Models and migrations (§4), `content:sync`, sources
- [ ] Territories from IBGE Localidades
- [ ] `BaseImporter`, `BrNumberParser`, `ImportRun`, Solid Queue, Mission Control
- [ ] Kamal deploy to Hetzner + Cloudflare + backups (deploy early, deploy often)

### Marco 1: Macro nacional
- [ ] `Bcb::SgsImporter`, `Ibge::SidraImporter`, `Bcb::FocusImporter`
- [ ] Indicator page: ECharts line chart, event markers, presidential-term band, real/nominal switch, explainer sections, CSV download
- [ ] `content/eventos.yml` with ~20–30 events, `mandatos.yml`
- [ ] Home with headline cards

### Marco 2: Fiscal dos estados
- [ ] `Tesouro::SiconfiImporter` (RREO/RGF line items for the 8 indicators), `CapagImporter`
- [ ] LRF reference lines on charts
- [ ] State map (27 UFs), state Raio-X pages
- [ ] Unemployment and income by state (PNAD) on state pages

### Marco 3: Municípios
- [ ] Municipal and state PIB, population by municipality
- [ ] `Pdet::CagedImporter` (+ backfill since Jan 2020), job totals, derived net balance per 1,000 jobs
- [ ] TopoJSON per state + full municipal map, drill-down
- [ ] Municipality Raio-X pages, rankings with population threshold, `pg_search`
- [ ] SEO: sitemap, meta tags, `schema.org/Dataset`, OG images

### Afterwards (no particular order)
- Reading list: papers and books linked to indicators ("Para entender melhor")
- Municipal fiscal data (SICONFI), state fiscal breakdowns (health, education, security, ICMS)
- Pre-2020 CAGED as a separate series, RAIS
- Public JSON API with `rate_limit`, embeddable charts
- New themes: violência, educação, meio ambiente, social

---

## 9. Risks

| Risk | Mitigation |
|---|---|
| Gov APIs slow, changing, or offline | Retries with backoff, archived raw files, freshness dashboard, failure alerts |
| CAGED file format changes or large files | Streaming parse, fixture tests with sample rows, `warning` status keeps the existing data |
| SICONFI line items differ across years and states | Mapping table per line item, checked against Tesouro's published totals |
| Misleading comparisons | Real values by default, per-capita and rate maps, population thresholds, visible caveats |
| Solo project stalls | Each milestone leaves the site usable and deployed |

---

## 10. First commands

```bash
rails new . --name=painel_brasil --database=postgresql --css=tailwind
bundle add rails-i18n faraday faraday-retry roo commonmarker pg_search pagy mission_control-jobs
bundle add --group=test webmock vcr
```
