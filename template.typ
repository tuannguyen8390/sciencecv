// sciencecv template. Edit cv.yaml and publication.bib, not this file.
#let cv = yaml("cv.yaml")
#let variant = sys.inputs.at("variant", default: cv.at("variant", default: "short"))
#assert(variant in ("short", "full"), message: "variant must be \"short\" or \"full\", not \"" + str(variant) + "\" (set in cv.yaml)")
#let m(s) = eval(str(s), mode: "markup")  // inline markup in text fields

#set document(title: cv.name + " CV", author: cv.name)
#set page(paper: "us-letter", margin: (x: 0.6in, top: 0.5in, bottom: 0.5in))
#set text(font: "New Computer Modern", size: 11pt)
#set par(leading: 0.45em, spacing: 0.6em, justify: false)
#set list(marker: [•], indent: 0.5em, body-indent: 0.5em, spacing: 0.45em)

// Section heading: small caps with a rule underneath.
#show heading.where(level: 1): it => block(above: 1em, below: 0.5em, width: 100%, breakable: false,
  stack(dir: ttb, spacing: 0.3em,
    smallcaps(text(size: 13pt, weight: "regular", it.body)),
    line(length: 100%, stroke: 0.5pt)))

#let sec(title, body) = {
  heading(level: 1, title)
  body
}

// Two-line entry: org / place on top, role / dates below, optional bullets.
#let entry(org, place, role, dates, bullets: ()) = block(above: 0.7em, below: 0pt, breakable: false)[
  #grid(columns: (1fr, auto), row-gutter: 0.3em,
    strong(m(org)), align(right, m(place)),
    text(size: 10pt, emph(m(role))), align(right, text(size: 10pt, emph(m(dates)))))
  #if variant == "full" and bullets.len() > 0 {
    set text(size: 10pt)
    [#list(..bullets.map(m)) <entry-bullets>]
  }
]

#let small-list(items) = {
  set text(size: 10pt)
  list(..items)
}

// site, email and phone are optional: a missing one is left out (no site: the name is not a link).
#let header() = {
  let email = cv.at("email", default: none)
  let phone = cv.at("phone", default: none)
  let site = cv.at("site", default: none)
  let name = text(size: 14pt, cv.name)
  grid(columns: (1fr, auto), row-gutter: 0.3em,
    strong(if site != none and site != "" { link(site, name) } else { name }),
    if email != none [#[Email: #link("mailto:" + email, email)] <header-email>],
    strong(m(cv.affiliation)),
    if phone != none [#[Mobile: #phone] <header-phone>])
}

#let renderers = (
  summary: () => sec("Summary", text(size: 10pt, m(cv.summary))),
  education: () => sec("Education", {
    for e in cv.education {
      entry(e.org, e.place, e.at("role", default: e.at("degree", default: "")), e.dates,
        bullets: e.at("bullets", default: ()))
    }
  }),
  experience: () => sec("Professional experience", {
    for e in cv.experience {
      entry(e.org, e.place, e.role, e.dates, bullets: e.at("bullets", default: ()))
    }
  }),
  publications: () => sec("Publications", {
    // Styles print initials with or without spaces ("T. V." or "T.V."), so match both.
    // An empty highlight_name means no highlighting (a pattern that matches nothing).
    let name = cv.at("highlight_name", default: none)
    name = if name == none { "" } else { str(name).trim() }
    let hl = if name == "" { "[^\\s\\S]" } else {
      name.replace(regex("\\.\\s+"), ".").replace(".", "\\.\\s?") + "†?"
    }
    show regex(hl): strong
    show ", others, ": ", et al., "
    set text(size: 10pt)
    bibliography("publication.bib", style: "elsevier-with-titles", full: true, title: none)
    if read("publication.bib").contains("†") { [#strong[† Equal contribution author] <equal-note>] }
  }),
  projects: () => sec("Projects", small-list(cv.projects.map(m))),
  funding: () => sec("Funding", small-list(cv.funding.map(f =>
    [*#m(f.funder)* | #m(f.title) | Role: #m(f.role) | Value: #m(f.value)]))),
  conferences: () => sec("Conferences and workshops", small-list(cv.conferences.map(c =>
    [*#m(c.name)* | #m(c.place) | #m(c.date) | _#m(c.role)_]))),
  awards: () => sec("Honours and awards", small-list(cv.awards.map(m))),
  skills: () => sec("Key skills", small-list(cv.skills.map(s => [*#m(s.label)*: #m(s.text)]))),
  references: () => sec("References", text(size: 10pt, m(cv.references))),
)

#header()
#assert(type(cv.sections) == array, message: "sections in cv.yaml must be a list, for example: sections: [education, experience]")
#for key in cv.sections {
  assert(key in renderers, message: "Unknown section \"" + str(key) + "\" in cv.yaml. Allowed: " + renderers.keys().join(", "))
  renderers.at(key)()
}
