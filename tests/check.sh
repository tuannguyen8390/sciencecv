#!/usr/bin/env bash
# Checks for sciencecv. Run from anywhere: bash tests/check.sh
# Check 1 uses your real cv.yaml and publication.bib. Checks 2-15 use the fixtures in
# tests/fixtures, so they pass whatever your own data contains. Check 16 looks at the Claude
# Code skill file. The last check looks for private details listed in
# tests/private-patterns.txt (optional; see AGENTS.md section 8).
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD

fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "ok: $1"; }
command -v typst >/dev/null 2>&1 || { echo "FAIL: typst not found; see AGENTS.md section 3" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Portable in-place edit (BSD and GNU): edit 's/old/new/' file
edit() { sed "$1" "$2" > "$2.new" && mv "$2.new" "$2"; }
# Scan folder $2 for any non-blank pattern line in file $1 (fixed strings, case-insensitive).
# Prints matches and returns 0 if something was found. Blank lines and #-comments are ignored,
# because an empty pattern would match every line.
leak_found() {
  local pats="$tmp/pats.$$"
  grep -v -e '^[[:space:]]*$' -e '^[[:space:]]*#' "$1" > "$pats" || true
  [ -s "$pats" ] || return 1
  grep -rIiF -f "$pats" "$2" --exclude-dir=.git --exclude=private-patterns.txt
}

# Make a fresh temp dir holding the real template plus the fixtures; print its path.
fresh() {
  local d
  d=$(mktemp -d "$tmp/case-XXXXXX")
  cp "$root/template.typ" "$d/"
  cp "$root/tests/fixtures/cv.yaml" "$root/tests/fixtures/publication.bib" "$d/"
  echo "$d"
}
headings() { typst eval 'query(heading).map(h => h.body.text)' --in "$1/template.typ" --format yaml 2>&1; }

# 1. Your real cv.yaml and publication.bib compile. Page count is information only.
mkdir "$tmp/real"
typst compile template.typ "$tmp/real/page-{p}.png" --format png --ppi 20 \
  || fail "your cv.yaml / publication.bib do not compile"
pages=$(ls "$tmp"/real/page-*.png | wc -l)
pass "compiles, $pages page(s)"
[ "$pages" -le 2 ] || echo "note: the CV runs to $pages pages (2 or fewer is usual)"

# 2. Variant: full shows bullets, short does not.
d=$(fresh)
full=$(typst eval 'query(<entry-bullets>).len()' --in "$d/template.typ" --input variant=full)
short=$(typst eval 'query(<entry-bullets>).len()' --in "$d/template.typ" --input variant=short)
[ "$full" -gt 0 ] || fail "variant=full shows no bullets"
[ "$short" -eq 0 ] || fail "variant=short still shows bullets"
pass "variant full/short"

# 3. Sections: only the listed sections render, in order.
d=$(fresh)
edit 's/^sections:.*/sections: [skills, education]/' "$d/cv.yaml"
heads=$(headings "$d")
echo "$heads" | tr -d '\n' | grep -q '^- Key skills- Education$' \
  || fail "sections [skills, education] rendered: $heads"
pass "section selection and order"

# 4. Equal-contribution note appears only if the .bib uses a dagger.
d=$(fresh)
with=$(typst eval 'query(<equal-note>).len()' --in "$d/template.typ")
edit 's/†//g' "$d/publication.bib"
without=$(typst eval 'query(<equal-note>).len()' --in "$d/template.typ")
[ "$with" -eq 1 ] || fail "equal-contribution note missing though .bib has a dagger"
[ "$without" -eq 0 ] || fail "equal-contribution note shown without any dagger"
pass "equal-contribution note"

# 5. All ten sections render, in the order given.
d=$(fresh)
edit 's/^sections:.*/sections: [summary, education, experience, publications, projects, funding, conferences, awards, skills, references]/' "$d/cv.yaml"
heads=$(headings "$d") || fail "all ten sections did not compile: $heads"
echo "$heads" | tr -d '\n' | grep -q '^- Summary- Education- Professional experience- Publications- Projects- Funding- Conferences and workshops- Honours and awards- Key skills- References$' \
  || fail "all ten sections rendered: $heads"
pass "all ten sections"

# 6. An unknown section name fails with a clear message.
d=$(fresh)
edit 's/^sections:.*/sections: [educatoin]/' "$d/cv.yaml"
if err=$(typst compile "$d/template.typ" "$d/bad.pdf" 2>&1); then
  fail "unknown section name compiled without error"
fi
echo "$err" | grep -q 'educatoin' || fail "error does not name the bad section: $err"
echo "$err" | grep -q 'education' || fail "error does not list allowed sections: $err"
pass "unknown section error"

# 7 and 8 use HTML export because no PDF text tool is installed; its text is greppable.
d=$(fresh)
typst compile --features html --format html "$d/template.typ" "$d/out.html" 2>/dev/null \
  || fail "fixture did not compile to html"

# 7. Reference lists print every author (no cut-off): the tenth author must appear.
grep -q 'Lastauthorzz' "$d/out.html" || fail "tenth author missing: reference list truncates authors"
pass "all authors printed"

# 8. A bib author list ending "and others" prints "et al.", not the word "others".
grep -q 'et al\.' "$d/out.html" || fail "'et al.' missing: 'and others' not replaced"
! grep -q ', others,' "$d/out.html" || fail "literal ', others,' still printed"
pass "et al. replacement"

# 9. email and phone are optional: without them neither line appears; with them both do.
# (The header grid is not part of the html export, so count labelled lines with typst eval.)
d=$(fresh)
n_email=$(typst eval 'query(<header-email>).len()' --in "$d/template.typ")
n_phone=$(typst eval 'query(<header-phone>).len()' --in "$d/template.typ")
[ "$n_email" -eq 1 ] && [ "$n_phone" -eq 1 ] || fail "email/phone missing from the header though set"
grep -v -e '^email:' -e '^phone:' "$d/cv.yaml" > "$d/cv.new" && mv "$d/cv.new" "$d/cv.yaml"
typst compile "$d/template.typ" "$d/nophone.pdf" 2>/dev/null || fail "cv.yaml without email and phone did not compile"
n_email=$(typst eval 'query(<header-email>).len()' --in "$d/template.typ")
n_phone=$(typst eval 'query(<header-phone>).len()' --in "$d/template.typ")
[ "$n_email" -eq 0 ] || fail "'Email:' line printed although email is absent"
[ "$n_phone" -eq 0 ] || fail "'Mobile:' line printed although phone is absent"
pass "email and phone optional"

# 10. An empty highlight_name means no highlighting and does not crash.
d=$(fresh)
edit 's/^highlight_name:.*/highlight_name: ""/' "$d/cv.yaml"
typst compile "$d/template.typ" "$d/ok.pdf" 2>&1 || fail "empty highlight_name did not compile"
pass "empty highlight_name"

# 11. sections that is not a list fails with a message naming the problem.
d=$(fresh)
edit 's/^sections:.*/sections: education/' "$d/cv.yaml"
if err=$(typst compile "$d/template.typ" "$d/bad.pdf" 2>&1); then
  fail "sections that is not a list compiled without error"
fi
echo "$err" | grep -q 'sections in cv.yaml must be a list' || fail "error does not explain sections must be a list: $err"
pass "sections must be a list"

# 12. A variant other than short or full fails and lists the allowed values.
d=$(fresh)
edit 's/^variant:.*/variant: medium/' "$d/cv.yaml"
if err=$(typst compile "$d/template.typ" "$d/bad.pdf" 2>&1); then
  fail "unknown variant compiled without error"
fi
echo "$err" | grep -q 'variant must be "short" or "full"' || fail "error does not list allowed variants: $err"
pass "unknown variant error"

# 13. site is optional: the fixture compiles, and so does one with no site line or an empty site.
d=$(fresh)
typst compile "$d/template.typ" "$d/with-site.pdf" 2>&1 || fail "fixture with site did not compile"
grep -v '^site:' "$d/cv.yaml" > "$d/cv.new" && mv "$d/cv.new" "$d/cv.yaml"
typst compile "$d/template.typ" "$d/nosite.pdf" 2>&1 || fail "cv.yaml without site did not compile"
d=$(fresh)
edit 's/^site:.*/site: ""/' "$d/cv.yaml"
typst compile "$d/template.typ" "$d/emptysite.pdf" 2>&1 || fail "empty site did not compile"
pass "site optional"

# 14. Education bullets: shown with variant full, hidden with short. Only education is listed,
# so any bullet found comes from an education entry.
d=$(fresh)
edit 's/^sections:.*/sections: [education]/' "$d/cv.yaml"
full=$(typst eval 'query(<entry-bullets>).len()' --in "$d/template.typ" --input variant=full)
short=$(typst eval 'query(<entry-bullets>).len()' --in "$d/template.typ" --input variant=short)
[ "$full" -gt 0 ] || fail "variant=full shows no education bullets"
[ "$short" -eq 0 ] || fail "variant=short still shows education bullets"
pass "education bullets"

# 15. The leak check ignores blank lines, flags a listed string that is present, passes one that is absent.
d=$(fresh)
printf 'sentinel-absent-xyz\n\n   \n# a comment\n' > "$tmp/test-pats.txt"
! leak_found "$tmp/test-pats.txt" "$d" >/dev/null || fail "leak check matched with only a blank line and an absent string"
printf '\nExample Institute\n' > "$tmp/test-pats.txt"
leak_found "$tmp/test-pats.txt" "$d" >/dev/null || fail "leak check missed a string that is present"
pass "leak check handles blank lines"

# 16. The Claude Code skill file exists and has the expected frontmatter and a pointer to AGENTS.md.
skill=.claude/skills/sciencecv/SKILL.md
[ -f "$skill" ] || fail "$skill is missing"
[ "$(head -n 1 "$skill")" = "---" ] || fail "$skill does not start with a --- frontmatter block"
fm=$(awk 'NR==1{next} /^---$/{exit} {print}' "$skill")
echo "$fm" | grep -q '^name: sciencecv$' || fail "$skill frontmatter lacks 'name: sciencecv'"
echo "$fm" | grep -q '^description: Use when' || fail "$skill frontmatter lacks a description starting 'Use when'"
awk 'NR==1{next} f{print} /^---$/{f=1}' "$skill" | grep -q 'AGENTS\.md' || fail "$skill body does not mention AGENTS.md"
pass "Claude Code skill file"

# 17. No private details anywhere in the folder.
if [ -f tests/private-patterns.txt ]; then
  if leak_found tests/private-patterns.txt .; then
    fail "private detail found (see lines above)"
  fi
  pass "no private details"
else
  echo "skip: tests/private-patterns.txt not found (leak check not run)"
fi

echo "ALL CHECKS PASSED"
