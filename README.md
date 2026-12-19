# sciencecv

A CV template for scientists. You write your details in two plain files, `cv.yaml` and `publication.bib`, and [Typst](https://typst.app) turns them into a clean PDF (`cv.pdf`) with a numbered reference list that prints every author. The layout is inspired by Alexander Amini's resume. The example in this folder is a real public profile with a fake email and phone number, so you can see how everything looks before you replace it with your own.

![Page 1 of the example CV](docs/example.png)

## The easy way: let an AI assistant set it up

You do not need to know git or the command line. Open this folder in an AI coding assistant (for example Claude Code) and paste this:

> Read AGENTS.md, then turn this template into my CV. Here is my current CV: ...

Replace the `...` with the text of your current CV (copy and paste it from Word, a PDF or your website). The assistant installs Typst if it is missing, fills in `cv.yaml` and `publication.bib`, builds the PDF and checks it. `AGENTS.md` is its instruction sheet. It is told not to invent anything, so expect it to ask you questions.

If you use Claude Code, open this folder and type `/sciencecv` instead. Any other AI assistant can use the prompt above.

## Doing it by hand

1. On GitHub, click "Use this template" (or download the folder as a zip).
2. Open `cv.yaml` and replace the example with your details. The comments in the file explain each part.
3. Open `publication.bib` and replace the example papers with yours.
4. Install Typst: `brew install typst` (macOS) or `winget install --id Typst.Typst` (Windows), or use the browser editor at https://typst.app. On Linux, download it from the [Typst releases page](https://github.com/typst/typst/releases). Then in a terminal inside the folder run:

   ```
   typst compile template.typ cv.pdf
   ```

   Or skip the install: go to https://typst.app, make a free project, upload the files from this folder and download the PDF.

Good to know:

- In `cv.yaml`, text can use `*bold*` and `_italic_`. To print a literal `$`, `#` or `@`, put a backslash in front: `\$`. `name`, `site`, `email` and `phone` are plain text.
- In `publication.bib`, use plain text. Put `†` after the family name of equal-contribution authors, for example `Rotllant†, Guiomar`.
- Set `highlight_name` to your name as initials plus family name (for example `T. V. Nguyen`) so it shows in bold in the paper list.
- To check your files, run `bash tests/check.sh`.

The template was tested with Typst 0.15.1.

## Put it online

If your copy is on GitHub, a workflow in `.github/workflows/build.yml` rebuilds `cv.pdf` each time you push a change to `cv.yaml`, `publication.bib` or `template.typ`. The workflow asks GitHub for the write access it needs to save the new PDF. If a build ever fails with a permissions error, open your repository's Settings, Actions, General, Workflow permissions, choose Read and write permissions, and Save. After each build the workflow adds its own commit, so run `git pull` before every `git push`, or your push will be rejected. `cv.pdf` is public if the repository is, so leave out the phone number and email if you do not want them shown (delete those lines in `cv.yaml`). It has run successfully on GitHub with Typst 0.15.1. If a build fails, open the Actions tab and read the error.

## What's in the box

| File | What it is |
|---|---|
| `cv.yaml` | Your details and settings. Edit this. |
| `publication.bib` | Your papers. Edit this. |
| `template.typ` | The layout. You rarely need to touch it. |
| `cv.pdf` | The built CV (the example until you rebuild it). |
| `AGENTS.md` | Instructions for an AI assistant. |
| `tests/check.sh` | Checks that everything still builds and behaves. |
| `tests/fixtures/` | Sample data used by those checks. |
| `.github/workflows/build.yml` | Rebuilds `cv.pdf` on GitHub. |
| `docs/` | The screenshot above (`docs/example.png`). |
| `LICENSE` | MIT licence. |

## Credits

The layout is inspired by [Alexander Amini's resume](https://www.mit.edu/~amini/resume.pdf). The template is by Tuan Nguyen. The setup-by-assistant pattern follows the sibling project [sciencefolio](https://github.com/tuannguyen8390/sciencefolio).

## Licence

MIT. See `LICENSE`.
