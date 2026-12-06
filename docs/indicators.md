# v1 indicators

What v1 shows, where each series comes from, and at what level and frequency. Terms are explained in [glossary.md](glossary.md).

## Nacional (macro): BCB SGS + IBGE SIDRA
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

## Regional: IBGE + PDET
| Indicator | Source | Level | Frequency |
|---|---|---|---|
| População | SIDRA (estimates + Censo 2022) | UF, Mun | annual |
| PIB e PIB per capita | SIDRA (PIB dos Municípios / Contas Regionais) | UF, Mun | annual (~2-year lag) |
| CAGED: hires, dismissals, net balance | PDET Novo CAGED raw files | UF, Mun × CNAE section | monthly |
| CAGED: total formal jobs (estoque) | PDET monthly summary spreadsheets (**to verify**) | UF, Mun | monthly |
| CAGED: net balance per 1,000 jobs | derived | UF, Mun | monthly |

## Fiscal dos estados: SICONFI + Tesouro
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
