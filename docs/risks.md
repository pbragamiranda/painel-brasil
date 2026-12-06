# Risks

| Risk | Mitigation |
|---|---|
| Gov APIs slow, changing, or offline | Retries with backoff, archived raw files, freshness dashboard, failure alerts |
| CAGED file format changes or large files | Streaming parse, fixture tests with sample rows, `warning` status keeps the existing data |
| SICONFI line items differ across years and states | Mapping table per line item, checked against Tesouro's published totals |
| Misleading comparisons | Real values by default, per-capita and rate maps, population thresholds, visible caveats |
| Solo project stalls | Each milestone leaves the site usable and deployed |
