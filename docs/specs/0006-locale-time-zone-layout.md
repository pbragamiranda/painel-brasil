---
job: "0006"
title: pt-BR locale, Brasília time zone and base layout (Marco 0, step 1)
size: S
---

# pt-BR locale, Brasília time zone and base layout

## Problem
The intent asks for the next single step from the plan. `PLAN.md` points to `docs/roadmap.md`, and ADR 0014 fixes the order: Marco 0 comes first. Its first bullet is "`rails new` (Postgres, Tailwind), pt-BR locale and time zone, layout, GitHub repo (MIT), CI". The repo already has `rails new` with Postgres and Tailwind, a public MIT repo (`LICENSE`) and CI (`.github/workflows/ci.yml`). Still missing: the app runs with the English locale and UTC, the `rails-i18n` gem isn't installed, the layout is the bare scaffold (no `lang`, header or footer), and there's no root page.

Everything after this depends on it. `CLAUDE.md` says "until then don't hard-code formats", and every later page (charts with "Atualizado em dd/mm/aaaa", currency in R$) needs pt-BR formats and Brasília time. This step finishes the first roadmap bullet and nothing more.

## Scope
**In scope**
- Add the `rails-i18n` gem. Set the default locale to `:"pt-BR"` and the application time zone to `"Brasilia"` (as in the i18n row of `docs/architecture.md`).
- Base application layout in pt-BR: `<html lang="pt-BR">`, a header with the site name linking to `/`, and a footer with the license and a "Ver o código" link to the GitHub repo.
- A placeholder root page (`/`) so the layout has a page to render. Marco 1's "Início" (headline cards) will replace it.
- Docs that travel with the change: tick the finished parts of the first Marco 0 bullet in `docs/roadmap.md`. Update the note "(pt-BR locale and the Brasília time zone are configured in Marco 0; until then don't hard-code formats)" in `CLAUDE.md` to say they're now configured. Add this spec under `docs/specs/`.

**Out of scope**
- Navigation links to `/macro`, `/regional`, `/fiscal`, `/fontes`, `/sobre` and so on. Those pages don't exist yet, so the links would 404. Each link gets added with its page.
- Home page headline cards (Marco 1).
- Models, migrations, `content:sync`, territories, importers, Solid Queue / Mission Control (the later Marco 0 bullets).
- Kamal deploy, Cloudflare, backups (the last Marco 0 bullet).
- Other locales or a locale switcher. The site is pt-BR only.
- Visual design beyond basic Tailwind spacing and typography (no logo, no colour palette, no dark mode).
- Analytics (Plausible/Umami), SEO meta tags, OG images (Marco 3).
- Changing CI, `.swfactory/` or `.devcontainer/`.

## Acceptance criteria
- **AC-1**: `I18n.default_locale` is `:"pt-BR"`, and a request to `/` with no locale parameter renders with `I18n.locale == :"pt-BR"`.
- **AC-2**: With the default locale, the number helpers return: `number_with_delimiter(1234567)` → `"1.234.567"`; `number_with_precision(1234.5, precision: 1)` → `"1.234,5"`; `number_to_percentage(10.5, precision: 1)` → `"10,5%"`.
- **AC-3**: With the default locale, `number_to_currency(1234.56)` returns `"R$ 1.234,56"`.
- **AC-4**: With the default locale, `I18n.l(Date.new(2026, 3, 5))` returns `"05/03/2026"`, `I18n.l(Date.new(2026, 3, 5), format: :long)` returns `"05 de março de 2026"`, and `I18n.l(Date.new(2026, 3, 1), format: "%b/%Y")` returns `"mar/2026"`.
- **AC-5**: `Time.zone.name` is `"Brasilia"`, and `Time.utc(2026, 1, 15, 15, 0).in_time_zone` shows hour `12:00` with UTC offset `-03:00`.
- **AC-6**: `GET /` returns 200. The page has `<html lang="pt-BR">`, the `<title>` `Painel Brasil`, an `h1` with `Painel Brasil`, and the text `Site em construção.`
- **AC-7**: Pages rendered with the application layout have a `header` containing a link with the text `Painel Brasil` and `href` `/`.
- **AC-8**: Pages rendered with the application layout have a `footer` containing the text `Código sob licença MIT` and a link `Ver o código` with `href` `https://github.com/pbragamiranda/painel-brasil`.

## UX notes
- All copy comes from `config/locales/pt-BR.yml` through `t(...)`, not literal strings in the views, so later pages follow the same pattern.
- Root page (`/`):
  - `h1`: "Painel Brasil"
  - paragraph: "Dados econômicos oficiais do Brasil, com contexto histórico e explicações em linguagem simples."
  - paragraph: "Site em construção."
- Header: the site name "Painel Brasil" as a link to `/`. Nothing else for now.
- Footer: "Código sob licença MIT · Ver o código" ("Ver o código" links to the repo, per ADR 0013).
- The existing `/up` health check keeps working. The system smoke test may switch from `/up` to `/`, since its comment says "replace once real pages exist".
- The layout uses semantic `header`, `main` and `footer` elements. It should read well on a phone (single column, no horizontal scroll at 375 px). This isn't an AC; reviewers check it by eye.

## Data / migration impact
None. No tables or columns change. `config.active_record.default_timezone` stays `:utc` (the Rails default), so timestamps are still stored in UTC and only shown in Brasília time. No existing data changes.

## Risks
- `rails-i18n` might not resolve against Rails 8.1.4 → version 8.1.0 (released 2025-11-24) follows the Rails 8.1 line. If `bundle add` fails, stop and report rather than pinning an older major.
- AC-5 assumes no daylight saving time (Brazil abolished it in 2019; tzdata gives -03:00 all year) → if Brazil brings DST back and tzdata changes, AC-5's January date would become -02:00. Low risk; fix the test then.
- The repo URL in AC-8 is hard-wired → keep it in one place (locale file or one config value).

## Sources
- `docs/roadmap.md`, Marco 0, first bullet: what's left of the first step.
- `docs/adr/0014-order-of-work.md`: Marco order (Marco 0 is the foundation, before Marco 1).
- `docs/architecture.md`, Tech stack, i18n row: `rails-i18n`, `default_locale: :"pt-BR"`, `time_zone: "Brasilia"`.
- `docs/site.md`, UI rules: pt-BR number formatting via Rails helpers, "Atualizado em dd/mm/aaaa", "em R$ de mmm/aaaa".
- `docs/adr/0013-open-source.md`: MIT license, "Ver o código" link.
- Repo state checked: `Gemfile` (no `rails-i18n`), `config/application.rb` (no time zone or locale set), only `config/locales/en.yml`, `config/routes.rb` (no root), `app/views/layouts/application.html.erb` (scaffold layout, no `lang`). `LICENSE` and `.github/workflows/ci.yml` are present.
- https://raw.githubusercontent.com/svenfuchs/rails-i18n/master/rails/locale/pt-BR.yml (read 2026-12-06): `date.formats.default "%d/%m/%Y"`, `long "%d de %B de %Y"`, `abbr_month_names` jan…dez, month names including "março"; `number.format` delimiter `.`, separator `,`; currency unit `R$`, format `"%u %n"`, precision 2; percentage format `"%n%"`.
- https://rubygems.org/gems/rails-i18n/versions/8.1.0: rails-i18n 8.1.0, released 2025-11-24.
- https://raw.githubusercontent.com/rails/rails/8-1-stable/activesupport/lib/active_support/values/time_zone.rb: `MAPPING` has `"Brasilia" => "America/Sao_Paulo"`.

## Open questions
None.
