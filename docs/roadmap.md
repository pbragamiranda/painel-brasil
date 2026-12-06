# Roadmap

Order of work, no dates ([ADR 0014](adr/0014-order-of-work.md)).

## Marco 0: Fundação
- [x] `rails new` (Postgres, Tailwind), pt-BR locale and time zone, layout, GitHub repo (MIT), CI
- [ ] Models and migrations (§4), `content:sync`, sources
- [ ] Territories from IBGE Localidades
- [ ] `BaseImporter`, `BrNumberParser`, `ImportRun`, Solid Queue, Mission Control
- [ ] Kamal deploy to Hetzner + Cloudflare + backups (deploy early, deploy often)

## Marco 1: Macro nacional
- [ ] `Bcb::SgsImporter`, `Ibge::SidraImporter`, `Bcb::FocusImporter`
- [ ] Indicator page: ECharts line chart, event markers, presidential-term band, real/nominal switch, explainer sections, CSV download
- [ ] `content/eventos.yml` with ~20–30 events, `mandatos.yml`
- [ ] Home with headline cards

## Marco 2: Fiscal dos estados
- [ ] `Tesouro::SiconfiImporter` (RREO/RGF line items for the 8 indicators), `CapagImporter`
- [ ] LRF reference lines on charts
- [ ] State map (27 UFs), state Raio-X pages
- [ ] Unemployment and income by state (PNAD) on state pages

## Marco 3: Municípios
- [ ] Municipal and state PIB, population by municipality
- [ ] `Pdet::CagedImporter` (+ backfill since Jan 2020), job totals, derived net balance per 1,000 jobs
- [ ] TopoJSON per state + full municipal map, drill-down
- [ ] Municipality Raio-X pages, rankings with population threshold, `pg_search`
- [ ] SEO: sitemap, meta tags, `schema.org/Dataset`, OG images

## Afterwards (no particular order)
- Reading list: papers and books linked to indicators ("Para entender melhor")
- Municipal fiscal data (SICONFI), state fiscal breakdowns (health, education, security, ICMS)
- Pre-2020 CAGED as a separate series, RAIS
- Public JSON API with `rate_limit`, embeddable charts
- New themes: violência, educação, meio ambiente, social
