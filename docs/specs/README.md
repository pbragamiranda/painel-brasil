# Specs

One spec per feature, named `NNNN-slug.md`. Each one is added in the PR that implements it.

Every spec has these sections: **Problem**, **Scope / Out of scope**, **Acceptance criteria** (numbered `AC-1`, `AC-2`, …, each one testable), **UX notes**, **Data / migration impact**, **Risks**, **Open questions** (must be empty before implementation starts).

Each acceptance criterion is covered by at least one test that names it: `test "AC-2: ..."` or a `# covers: AC-2` comment (see `.swfactory/profile.yml`).
