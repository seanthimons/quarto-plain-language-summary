#!/usr/bin/env bash
# Render as a consumer in a clean directory. Requires Quarto and pdftotext.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
quarto add "$root" --no-prompt
cp "$root/example.qmd" .

render() {
  if ! quarto render "$1" --to "$2" > render.log 2>&1; then
    cat render.log >&2
    exit 1
  fi
}

render example.qmd html
grep -Fq 'id="plain-language-summary" class="level1 unnumbered"' example.html
grep -Fq '<strong>40 sites</strong>' example.html
grep -Fq 'class="header-section-number">1</span> Introduction' example.html

cat > summary.qmd <<'QMD'
---
filters: [plain-language-summary]
plain-language-summary-title: What we learned
plain-language-summary: |
  We sampled **forty sites**.

  - More tests are planned.
---

## Abstract

Technical findings.

### Design

Pilot design.

## Introduction

Body text.
QMD

render summary.qmd html
grep -Fq 'id="plain-language-summary" class="level2 unnumbered"' summary.html
grep -Fq '<strong>forty sites</strong>' summary.html
grep -Fq '<li>More tests are planned.</li>' summary.html
render summary.qmd docx
quarto pandoc summary.docx -t plain > word.txt
render summary.qmd typst
pdftotext summary.pdf pdf.txt
for file in word.txt pdf.txt; do
  [[ $(grep -c 'What we learned' "$file") == 1 ]]
  tr '\n' ' ' < "$file" | grep -Eq 'Pilot design.*What we learned.*forty sites.*More tests.*Introduction'
done

printf '\n## Plain language summary\n\nAnother summary.\n' >> summary.qmd
if quarto render summary.qmd --to html > render.log 2>&1; then
  echo 'Expected a conflict between Markdown and YAML summaries' >&2
  exit 1
fi
grep -Fq 'either the YAML field or the Markdown section' render.log
cat > absent.qmd <<'QMD'
---
filters: [plain-language-summary]
---

# Introduction

Ordinary paper.
QMD
render absent.qmd html
grep -Fq "Ordinary paper." absent.html
if grep -q "plain-language-summary" absent.html; then
  echo "Unexpected summary in a document without one" >&2
  exit 1
fi

echo 'Summary checks passed for HTML, Word and Typst.'
