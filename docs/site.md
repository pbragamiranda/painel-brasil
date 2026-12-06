# Site structure and UI rules (pt-BR)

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
