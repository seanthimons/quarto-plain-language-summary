# Plain language summary for Quarto

Write a summary once and show it between the abstract and introduction in HTML,
Word and Typst PDF. The filter creates an unnumbered section using ordinary
Pandoc blocks. It preserves Markdown formatting and leaves the wording to you.

## Install

Run this command from your Quarto project.

```sh
quarto add seanthimons/quarto-plain-language-summary
```

Then add `plain-language-summary` to your document's `filters` list.
See [example.qmd](example.qmd) for a complete paper.

## Write the summary in the paper

Use a heading when your text includes computed results. Put the summary after
the abstract and before the introduction. The filter keeps it there and adds
`.unnumbered` automatically.

```markdown
---
filters: [plain-language-summary]
abstract: Detection frequencies varied across four regions.
---

# Plain language summary

About one in three water samples contained chemicals called PFAS.
We found them most often in the South.

# Introduction
```

For a different heading, give it the same identifier, for example
`# What we learned {#plain-language-summary}`. Use a heading in the main document
body, outside a fenced div. Existing classes such as `.unlisted` are preserved.

If you use [abstract-section](https://github.com/pandoc-ext/abstract-section),
put it first. Both sections can then use inline R values from an earlier setup chunk.

```yaml
filters: [abstract-section, plain-language-summary]
```

## Or supply the summary in YAML

For text shared across documents, use the `plain-language-summary` field.
The optional title defaults to “Plain language summary”.

```yaml
filters: [plain-language-summary]
plain-language-summary-title: What we learned
plain-language-summary: |
  We checked water samples from **40 sites**.

  About one in three samples contained chemicals called PFAS.
```

The filter inserts the section at the start of the body, after any title-block
abstract. If the first heading is still `# Abstract`, the summary follows that
section. The new heading uses the first heading's level, or level one if there
are no headings. Supplying both the YAML text and a summary heading stops the
render with a diagnostic. Omitting both leaves the document without a summary.

## Why keep the section in the body?

An abstract filter can move prose into metadata because many templates print
an abstract. A template that ignores `plain-language-summary` would silently
lose the same prose. This filter instead consumes the YAML field and prints
the summary in the body. If a journal template already places the field in
its own front matter, use that template's field directly and omit this filter.

## Try it

```sh
quarto render example.qmd --to html
quarto render example.qmd --to typst
quarto render example.qmd --to docx
tests/check.sh
```

The checks install the extension into a temporary project and inspect all three
outputs. They require Bash, Quarto and Poppler's `pdftotext`. The filter itself
needs only Quarto. Tested with Quarto 1.10.18.
