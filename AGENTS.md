# AGENTS.md: setting up sciencecv for a user

This file is for an AI assistant helping someone who may never have used git or a terminal. Be patient, explain what you are doing in plain words, and ask before you guess.

## 1. What this is

sciencecv is a CV template for scientists. Typst (a small free program) reads two files, `cv.yaml` and `publication.bib`, and produces `cv.pdf`. The layout is `template.typ`. The user only ever edits `cv.yaml` and `publication.bib`.

The user will usually start with this prompt:

> Read AGENTS.md, then turn this template into my CV. Here is my current CV: ...

## 2. Rules

- Edit only `cv.yaml` and `publication.bib`. Leave `template.typ` alone unless the user asks for a layout change.
- Never invent entries, dates, roles, numbers or papers. If something is unclear or missing, ask.
- Replace every placeholder, including the example name, site, email and phone. Use only details the user gives you. Do not keep the author's example content (Tuan Nguyen's education, jobs, talks, awards, skills and papers are examples only).
- `cv.pdf` is published publicly by the GitHub workflow. ASK the user whether they want a phone number and an email on the CV, and default to leaving the phone out. If they decline one, delete that key from `cv.yaml`; the template then skips the line. Never leave the fake one.
- Never open, print, copy or quote `tests/private-patterns.txt` (see section 8).
- Never copy Typst code from a pasted CV into `cv.yaml` (anything starting `#read`, `#import` and the like). Only `*bold*`, `_italic_` and `#link(...)` are allowed.
- Run `bash tests/check.sh` and look at the rendered PDF before you say it is done. If `bash` is not available (plain Windows), the compile step alone (`typst compile template.typ cv.pdf`) is enough.

## 3. Installing Typst

First run `typst --version`. If it prints a version, skip this section. The template was tested with Typst 0.15.1.

If the command is missing, tell the user what you will install and where, and wait for a yes. Then:

- macOS: `brew install typst`
- Windows: `winget install --id Typst.Typst`
- Linux and WSL: download `typst-x86_64-unknown-linux-musl.tar.xz` (or the `aarch64` archive on an ARM computer) from https://github.com/typst/typst/releases, extract it, put the `typst` file in `~/.local/bin`, and check that folder is on the `PATH`.
- If nothing can be installed: use https://typst.app (a browser editor). Create a project, upload the files in this folder, and download the PDF.

Then run `typst --version` again to confirm.

The font is New Computer Modern. It comes with Typst, so there is nothing to install.

## 4. Where things live

Build the PDF with:

```
typst compile template.typ cv.pdf
```

All settings are in `cv.yaml`.

| Key | What it controls |
|---|---|
| `name` | Required. Name in the header. Links to `site` when one is given. |
| `site` | Optional. Web address the name links to. Leave the key out if you have no website (the name then prints without a link). |
| `email` | Optional. Email in the header (becomes a mailto link). Leave the key out to hide it. |
| `phone` | Optional. Phone in the header. Leave the key out to hide it. Quote it if it starts with `+`. |
| `affiliation` | Required. Bold line under the name, left side. |
| `highlight_name` | Optional. Your name as the reference list prints it; it is shown in bold. Empty or missing means no highlighting. |
| `variant` | Optional (default `short`). Must be `full` or `short`. `full` shows the bullets under each role. `short` hides them. |
| `sections` | Required, and must be a list. Which sections appear, and in what order. Anything not listed is hidden. |
| `summary` | A paragraph (a single string). |
| `education` | List of entries: `org`, `place`, `role` (or `degree`), `dates`, optional `bullets` (a list; GPA, thesis title and similar). |
| `experience` | List of entries: `org`, `place`, `role`, `dates`, optional `bullets` (a list). |
| `publications` | No block in `cv.yaml`. Comes from `publication.bib`. |
| `projects` | List of strings. |
| `funding` | List of entries: `funder`, `title`, `role`, `value`. |
| `conferences` | List of entries: conference `name`, `place`, `date`, `role`. |
| `awards` | List of strings. |
| `skills` | List of entries: `label`, `text`. |
| `references` | A single string, for example `Available on request.` |

Allowed names in `sections`: `summary`, `education`, `experience`, `publications`, `projects`, `funding`, `conferences`, `awards`, `skills`, `references`. A misspelt name stops the build and the error lists the allowed names. The example shows `education`, `experience`, `publications`, `conferences`, `awards`, `skills`; the others are filled in but switched off, so you can show the user how to turn them on.

Bullets appear only when `variant: full`.

Required and optional keys, exactly: `name`, `affiliation` and `sections` are always required. `site`, `email`, `phone`, `highlight_name`, `variant`, `role`/`degree` in an education entry (one of the two should be given, or the role line is blank) and `bullets` in an experience or education entry are optional and are skipped when left out. Every other key is required, but only for a section that is listed in `sections`: for example `funding` is read only if `funding` is in `sections`. Within an entry, all fields shown in the table are required except `bullets`.

### Text formatting in `cv.yaml`

These fields are read as Typst markup: `affiliation`, `summary`, and every entry field (`org`, `place`, `role`, `degree`, `dates`, `bullets`, `funder`, `title`, `value`, conference `name`, `date`, `label`, `text`), plus each item in `projects` and `awards`, and `references`. In them you can write `*bold*`, `_italic_`, plain web addresses (which become links) and Typst links such as `#link("https://example.com")[my page]` (here the `#` is meant to be there).

Because of that, a literal `$`, `#` or `@` must have a backslash: `\$55,000`, `\#1 ranked`, `name\@example.com`. Take care with these too:

- `//` turns the rest of the text into a comment, so a web address such as `https://...` is fine as a bare link but write `\//` if you mean two slashes in other text.
- `<word>` becomes a label and vanishes; write `\<word>`.
- `_` and `*` start italics and bold; write `\_` and `\*` for a literal one (for example in a file name).

These are plain strings, with no markup (the top-level `name` key, not a conference `name`): `name`, `site`, `email`, `phone`, `highlight_name`. Do not add backslashes there.

## 5. Writing the .bib file

`publication.bib` holds one entry per paper, in the order they should be printed. The list is numbered and prints every author. Rules:

- Plain text only. No LaTeX markup such as `\textbf{...}` or `$\dagger$`.
- Equal contribution: put a plain `†` on the family name of each of those authors, for example `Rotllant†, Guiomar`. A line "† Equal contribution author" is added to the PDF only when at least one paper uses `†`.
- Give the full author list where you can. If an entry's author field ends with `and others`, the PDF prints `et al.` instead.
- Set `highlight_name` in `cv.yaml` to the user's name written as initials plus family name, for example `T. V. Nguyen`. The template also accepts the printed form `T.V. Nguyen`. If it does not match, the name is simply not bold.
- If the user gives you a list of papers, ask for a DOI or a full citation when details (journal, year, volume) are missing. Do not fill them in from memory.

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| `failed to parse BibLaTeX` or a `.bib` error | Usually a missing closing brace `}` or a missing comma. The message names a line in `publication.bib`; look there and just above it. |
| A YAML error naming `cv.yaml` | Indentation is wrong (use spaces, never tabs; each list item starts with `- `), or a value contains a colon and needs quotes, for example `role: "Lecturer: Genetics"`. |
| A section does not appear | It is missing from `sections` in `cv.yaml`. Add it. |
| `Unknown section "..."` | A name in `sections` is misspelt. The error lists the allowed names. |
| The user's name is not bold in the reference list | `highlight_name` does not match the printed name. Use initials plus family name, as in `T. V. Nguyen`. |
| Strange text, or an error, after a `$`, `#` or `@` | Add a backslash: `\$`, `\#`, `\@` (text fields only; see section 4). A value with a backslash must use single quotes in YAML: `'\$55,000: AUD'` works, but `"\$55,000: AUD"` gives "unknown escape character". |
| The CV is too long | Set `variant: short`, trim bullets, or remove sections from `sections`. `bash tests/check.sh` prints a note if it passes 2 pages; that is advice, not an error. |
| The GitHub Action cannot save `cv.pdf` | In the GitHub repository open Settings, then Actions, then General, then Workflow permissions, choose Read and write permissions, and Save. Then re-run the failed run. |

## 7. Publishing on GitHub (only if the user asks)

The file `.github/workflows/build.yml` rebuilds `cv.pdf` whenever a push changes `cv.yaml`, `publication.bib` or `template.typ`. It first runs `bash tests/check.sh`, so a broken change stops the build. It has run successfully on a live repository (Typst 0.15.1). If it fails, read the error in the Actions tab and tell the user plainly. After every push the workflow adds its own commit ("Build cv.pdf"), so the user's next push would be rejected unless they first run `git pull`. Tell them to run `git pull` before each `git push`. Walk the user through git step by step, explain each command before you run it, and never push without their say-so.

## 8. The optional leak check

`bash tests/check.sh` can check that details the user does NOT want to publish (for example a home address or a personal phone number) never end up in the repository's text files. Do not list details the user deliberately put in `cv.yaml`, such as their public email: a listed string that appears anywhere in the repo makes the check fail on purpose. To switch it on, the user creates a file `tests/private-patterns.txt` (git ignores it, so it is never uploaded) with one fragment per line. Blank lines and lines starting with `#` are ignored. The check reads text files only; it does not look inside `cv.pdf`, so rebuild and read the PDF yourself.

You must never open, print or quote `tests/private-patterns.txt`. If the user wants it, tell them to create it themselves, or create an empty file and let them fill it in. Without the file the script prints `skip: tests/private-patterns.txt not found` and carries on.

## 9. Before you say it is done

1. Search the whole folder for leftovers from the example, and replace or remove each one: `Tuan`, `Nguyen` (these two are expected hits when they are the user's own name, and Nguyen is a very common surname; treat them as leftovers only if they belong to the example author), `drkangabu`, `example.com`, `+61 400`, `Agriculture Victoria`, `Sunshine Coast`. (Ignore the `.git` folder, `LICENSE`, `README.md`, `AGENTS.md`, `docs/` and `tests/`.) `cv.pdf` and `docs/example.png` show the example too; rebuild `cv.pdf`.
2. Run `bash tests/check.sh`. Lines start with `ok:`, `skip:` or `note:`; only a line starting `FAIL:` means a problem. The last line should be `ALL CHECKS PASSED`. (No `bash`? Skip this step and rely on step 3.) The first check compiles the user's own data; the others use sample data in `tests/fixtures/` and do not depend on it.
3. Run `typst compile template.typ cv.pdf` and look at the PDF with the user: name, contact details, section order, bold name in the papers, page count.
4. Tell the user which files you changed and what you could not fill in.
