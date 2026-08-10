# descriptions/

Narrative planning documents (prose, not data). Each is a LaTeX source that
renders to PDF; both the `.tex` source and the final `.pdf` are tracked, while
LaTeX build artifacts are gitignored.

Build a document:

```sh
cd project_management/descriptions
latexmk -pdf scope.tex   # produces scope.pdf
latexmk -c    scope.tex  # remove aux files
```

| Document    | Purpose                                                        |
|-------------|----------------------------------------------------------------|
| `scope.tex` | Project Scope Statement (PMI) — background, objectives, deliverables, scope boundaries, assumptions, constraints, success criteria. |
| `dmp.tex`   | Data Management Plan — full operational DMP on the Research Council of Finland 5-question structure (datasets, legal/ethical, metadata, storage, opening/archiving). Expands the application brief DMP; deliverable for milestone `m-dmp`. Living doc, reviewed annually. |
| `data-infrastructure.tex` | Internal operational guide to the data/computing tools (Roihu, Allas, IDA, Qvain, Etsin, PAS/DPS, GitHub, Zenodo): summary table, per-system notes, and the end-to-end workflow with a TikZ schema. Internal, not a deliverable. |
| `agenda.tex` | Project Agenda — every dated item in the plan (phases, obligations, deliverables, milestones, mobility) in one chronological table. Answers *when*. The table is **generated**: `\input`s `../generated/agenda-table.tex`, so run `tools/agenda.R` before `latexmk`. |
| `reporting.tex` | Reporting Obligations — what the RCF requires, who owns each duty, what discharges it, per-duty checklists, and open items for LUKE. Answers *how*. Cross-references `agenda.pdf` rather than repeating its dates. |

`agenda.tex` depends on generated input, so its build has an extra step:

```sh
Rscript project_management/tools/agenda.R
cd project_management/descriptions && latexmk -pdf agenda.tex
```
