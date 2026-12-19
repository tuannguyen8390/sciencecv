---
name: sciencecv
description: Use when the user wants to turn this sciencecv template repository into their own CV, set up the CV, or build their CV PDF from a pasted CV, resume or publication list
---

# sciencecv setup

This skill only starts the job. The full instructions are in `AGENTS.md` at the repository root.

1. Read `AGENTS.md` completely before doing anything else, then follow it exactly. It holds the rules, the field reference, the Typst install steps, the troubleshooting table and the finishing checklist.
2. Open by asking the user to paste their current CV (text, or a link to it) and, if they have one, their publication list as BibTeX. If they would rather not paste it, ask where the files are.
3. Even if the user is in a hurry, keep these points:
   - Never invent entries, dates, roles, numbers or papers. Ask instead.
   - `cv.pdf` is published publicly, so ask whether to include a phone number and an email. Default: leave the phone out.
   - Never open, print or quote `tests/private-patterns.txt`.
   - Do not stop until `bash tests/check.sh` has passed and you have looked at the rendered PDF with the user.
