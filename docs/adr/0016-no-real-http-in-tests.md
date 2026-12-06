# 0016. No real HTTP in tests

- **Status:** accepted
- **Origin:** PR #7 (2026-12-06)

## Decision

WebMock blocks all real network access in tests (`disable_net_connect!`). Only the app itself and the dev container's browser are allowed. External APIs are stubbed with small sample files in `test/fixtures/files/`. `test/lib/network_isolation_test.rb` guards the rule.

## Context

Importers call official APIs (BCB, IBGE, SICONFI, PDET) ([ADR 0004](0004-data-sources.md)). Real calls make tests slow, flaky and dependent on changing data, and put load on public services. Agents running tests in the software factory must be offline.

## Consequences

Every importer needs fixture files of real responses, stored small. `.swfactory/profile.yml` lists the data-source hosts.
