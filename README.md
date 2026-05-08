# Curriculum Vitae — Typst

A single-source academic CV compiled from structured YAML data using [Typst](https://typst.app/).

## Philosophy

- **Data in YAML**: All content lives in `curriculum_vitae.yaml` — appointments, publications, talks, grants, etc.
- **Style in Typst**: The `template.typ` file controls layout, typography, and formatting.
- **Multiple outputs**: Build a full CV or a short (two-page) variant from the same data by filtering on the `twopage` flag.

## Dependencies

- [Typst](https://github.com/typst/typst) ≥ 0.11
- System fonts: **IBM Plex Sans** and **Libertinus Serif** (or edit `template.typ` to use your preferred fonts)
- [hayagriva](https://github.com/typst/hayagriva) CLI (for converting `.bib` to Hayagriva YAML)
  - `cargo install hayagriva --features cli`
  - The `Makefile` auto-converts `knaap.bib` → `convertedbib.yml` on each build

## Build

```bash
# Full CV
make

# Short CV (twopage entries only)
make short

# Clean build artifacts
make clean
```

## File overview

| File | Purpose |
|------|---------|
| `curriculum_vitae.yaml` | CV content (edit this) |
| `knaap.bib` | Bibliography for `citekey` entries |
| `template.typ` | Typst template (layout & styling) |
| `Makefile` | Build commands |

## Customizing

1. **Edit content**: Modify `curriculum_vitae.yaml`. Set `twopage: true` on entries you want in the short CV.
2. **Edit style**: Tweak fonts, colors, spacing in `template.typ`.
3. **Update date**: The footer date is set via `--input date="Month Year"` (defaults to "May 2026").

## YAML structure

Key top-level fields in `curriculum_vitae.yaml`:

- `name`, `address`, `email`, `tel`, `www`, `orcid`, `github`, `scholar`
- `appointment` — list of `{place, info: [{position, dept, date}]}`
- `editorial` — list of `{journal, role, date}`
- `education` — list of `{degree, place, date, specialty}`
- `publication` — list with flags `book`, `academic`, `report`, `manuscript`, `twopage`, and optional `citekey`
- `software` — list with optional `citekey`
- `grants`, `invited_talk`, `conference`, `awards`
- `workshops`, `uci_teaching`, `ucr_teaching`, `uic_teaching`, `umd_teaching`
- `service`, `competencies`
- `media_coverage`

## License

MIT

