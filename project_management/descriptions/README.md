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
