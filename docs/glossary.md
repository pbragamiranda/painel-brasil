# Glossary

Brazilian economic and fiscal terms used in the code, content and UI. UI copy is in Portuguese. Code identifiers are in English unless the term has no good translation (e.g. `caged`, `siconfi`).

## Sources and systems

| Term | Meaning |
|---|---|
| **BCB** | Banco Central do Brasil. Source of Selic, PTAX, IBC-Br, Focus and fiscal aggregates. |
| **SGS** | BCB's *Sistema Gerenciador de Séries Temporais*. Time series by numeric code (e.g. 432 = Selic meta, 433 = IPCA monthly). |
| **Olinda** | BCB's OData API platform (PTAX, Focus expectations). |
| **IBGE** | Instituto Brasileiro de Geografia e Estatística. Source of PIB, IPCA index, PNAD, population, territories and maps. |
| **SIDRA** | IBGE's table API (*Sistema IBGE de Recuperação Automática*). Data by table number (e.g. 1737 = IPCA index). |
| **Localidades** | IBGE API listing regions, states and municipalities with their codes. |
| **Malhas** | IBGE geographic meshes (GeoJSON), simplified into TopoJSON for maps. |
| **Tesouro / STN** | Tesouro Nacional. Publishes SICONFI data and CAPAG. |
| **SICONFI** | Tesouro's system where states and municipalities file fiscal reports (RREO, RGF, DCA). |
| **PDET / MTE** | Ministério do Trabalho e Emprego's labour statistics portal. Publishes Novo CAGED files. |

## Indicators

| Term | Meaning |
|---|---|
| **PIB** | GDP. Quarterly national accounts; annual for states and municipalities (about a 2-year lag). |
| **IBC-Br** | BCB's monthly economic activity index, a GDP proxy. |
| **IPCA** | Official consumer price index (IBGE). Used to convert nominal values into real values. |
| **Selic (meta)** | Policy interest rate target set by the Copom. |
| **PTAX** | BCB's reference USD/BRL exchange rate (we show the *venda*, sell rate). |
| **Focus** | BCB's weekly survey of market expectations (IPCA, Selic, PIB). |
| **PNAD Contínua** | IBGE's household survey. Source of unemployment (*taxa de desocupação*) and average real income (*rendimento médio real*). |
| **Dívida bruta do governo geral** | Gross general government debt, shown as % of PIB. |
| **Resultado primário** | Primary balance: revenue minus non-interest spending. |
| **Novo CAGED** | Monthly formal-job flows (hires *admissões*, dismissals *desligamentos*, net balance *saldo*). Series from Jan 2020; not comparable with the earlier CAGED. |
| **Estoque** | Stock of formal jobs at a point in time (as opposed to monthly flows). |
| **Fora do prazo** | Late CAGED declarations, published in separate files. |
| **CNAE** | National classification of economic activities. We break down by CNAE *seção* (letter A–U). |

## State fiscal terms

| Term | Meaning |
|---|---|
| **RREO** | *Relatório Resumido da Execução Orçamentária*. Bimonthly budget execution report. |
| **RGF** | *Relatório de Gestão Fiscal*. Four-monthly fiscal management report (personnel, debt). |
| **DCA** | *Declaração de Contas Anuais*. Annual accounts. |
| **RCL** | *Receita Corrente Líquida*. Net current revenue. The denominator for the LRF limits. |
| **LRF** | *Lei de Responsabilidade Fiscal* (LC 101/2000). Sets limits such as personnel spending / RCL. The reference lines we draw for a state's Executive branch: 49% maximum, 46.55% prudential (95% of the maximum); 60% is the state's total across all branches. |
| **DCL** | *Dívida Consolidada Líquida*. Net consolidated debt. Reference line at 200% of RCL for states. |
| **CAPAG** | Tesouro's rating of a government's capacity to pay (A–D). Categorical, stored as text. |
| **FPE** | *Fundo de Participação dos Estados*. Federal revenue-sharing transfers to states. |
| **RPPS** | *Regime Próprio de Previdência Social*. Civil servants' pension scheme; source of the pension deficit (*déficit previdenciário*). |
| **Poder** | Branch of government (*executivo*, *legislativo*, *judiciário*). Fiscal breakdowns use `poder:<branch>`. |

## Territories

| Term | Meaning |
|---|---|
| **UF** | *Unidade da Federação*. One of the 26 states + Distrito Federal (27). Identified by `uf_sigla` (e.g. `SP`). |
| **Município** | Municipality (5,570). Identified by the **7-digit IBGE code**. Normalize 6-digit codes from other sources. |
| **Região** | Macro-region (Norte, Nordeste, Centro-Oeste, Sudeste, Sul). |

## Product terms

| Term | Meaning |
|---|---|
| **Real / nominal** | Nominal values are stored. Real values are computed when the page is shown, using the latest IPCA ("em R$ de mmm/aaaa (IPCA)"). Real is the default for monetary series. |
| **Raio-X** | A territory page showing every available indicator, compared with the state and national figures. |
| **Marco** | A milestone in the [roadmap](roadmap.md) (Marco 0–3). |
| **Explainer sections** | Fixed sections per indicator: *O que é*, *Como ler*, *Por que importa*, *Limitações*. |
| **Eventos / mandatos** | Historical event markers and presidential terms drawn on charts (`content/eventos.yml`, `content/mandatos.yml`). |
