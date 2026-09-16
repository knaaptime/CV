// Elijah Knaap CV — Acadennial-based Template
// Compiled from curriculum_vitae.yaml via Typst
// Usage: typst compile template.typ eknaap_cv.pdf
//        typst compile --input twopage=true template.typ eknaap_cv_short.pdf

#import "@preview/acadennial-cv:0.1.0": *

// --------------------------------------------------
// Data Loading
// --------------------------------------------------
#let data = yaml("curriculum_vitae.yaml")
#let twopage = sys.inputs.at("twopage", default: "false") == "true"
#let last-updated = sys.inputs.at("date", default: "August 2026")

// Bibliography data (Hayagriva YAML converted from knaap.bib)
#let bib = yaml("convertedbib.yml")

// --------------------------------------------------
// Column Configuration
// --------------------------------------------------
#let col-cfg = (
  c1-len: 15%,
  c2-len: 1fr,
  c3-len: auto,
  col-gutter: 1em,
)

#let employment-head = employment-head.with(..col-cfg)
#let employment-head-item = employment-head-item.with(..col-cfg)
#let employment-head-item-list = employment-head-item-list.with(..col-cfg)
#let meta-entry = meta-entry.with(..col-cfg)
#let meta-entry-item = meta-entry-item.with(..col-cfg)
#let meta-entry-item-list = meta-entry-item-list.with(..col-cfg)

// --------------------------------------------------
// Helpers
// --------------------------------------------------

// Recursively flatten YAML arrays into a single string
#let flatten-yaml(val) = {
  if val == none { return none }
  if type(val) == str { return val }
  if type(val) == array {
    let parts = ()
    for v in val {
      let f = flatten-yaml(v)
      if f != none { parts.push(f) }
    }
    return parts.join(" ")
  }
  return str(val)
}

// Parse a single markdown pattern
#let parse-pattern(text, open, close, paren-open: none, paren-close: none) = {
  let parts = text.split(open)
  if parts.len() <= 1 { return (text, none, "") }
  let before = parts.first()
  let rest = parts.slice(1).join(open)
  let close-parts = rest.split(close)
  if close-parts.len() <= 1 { return (text, none, "") }
  let inner = close-parts.first()
  let after = close-parts.slice(1).join(close)

  if paren-open != none {
    let url-parts = after.split(paren-open)
    if url-parts.len() <= 1 { return (text, none, "") }
    let url-rest = url-parts.slice(1).join(paren-open)
    let url-close-parts = url-rest.split(paren-close)
    if url-close-parts.len() <= 1 { return (text, none, "") }
    let url = url-close-parts.first()
    after = url-close-parts.slice(1).join(paren-close)
    return (before, (inner, url), after)
  }

  (before, (inner, ""), after)
}

// Convert simple Markdown to Typst content
#let md-to-typst(text-str) = {
  if text-str == none { return none }
  let t = str(flatten-yaml(text-str))

  let result = []
  let remaining = t

  while remaining.len() > 0 {
    let link-pos = remaining.find("[")
    let code-pos = remaining.find("`")
    let bold-pos = remaining.find("**")

    let earliest = none
    let kind = none

    if link-pos != none { earliest = link-pos; kind = "link" }
    if code-pos != none and (earliest == none or code-pos < earliest) { earliest = code-pos; kind = "code" }
    if bold-pos != none and (earliest == none or bold-pos < earliest) { earliest = bold-pos; kind = "bold" }

    if kind == none {
      let italic-pos = remaining.find("*")
      if italic-pos != none {
        if remaining.slice(italic-pos, italic-pos + 2) != "**" {
          kind = "italic"
          earliest = italic-pos
        }
      }
    }

    if kind == none {
      result += remaining
      break
    }

    if kind == "link" {
      let (before, match, after) = parse-pattern(remaining, "[", "]", paren-open: "(", paren-close: ")")
      if match == none {
        result += remaining
        break
      }
      result += before
      let link-text = match.at(0).replace("`", "")
      result += link(match.at(1))[#link-text]
      remaining = after
    } else if kind == "code" {
      let (before, match, after) = parse-pattern(remaining, "`", "`")
      if match == none {
        result += remaining
        break
      }
      result += before
      result += raw(match.at(0), lang: none)
      remaining = after
    } else if kind == "bold" {
      let (before, match, after) = parse-pattern(remaining, "**", "**")
      if match == none {
        result += remaining
        break
      }
      result += before
      result += strong(match.at(0))
      remaining = after
    } else if kind == "italic" {
      let (before, match, after) = parse-pattern(remaining, "*", "*")
      if match == none {
        result += remaining
        break
      }
      result += before
      result += emph(match.at(0))
      remaining = after
    }
  }

  result
}

// Bold "Knaap" and variants in author strings
#let highlight-name(text-str) = {
  if text-str == none { return none }
  let t = str(flatten-yaml(text-str))
  t = t.replace("**", "")

  let names = ("Elijah Knaap", "Eli Knaap", "E. Knaap", "Knaap, Elijah", "Knaap, Eli", "Knaap, E.")
  for name in names {
    let parts = t.split(name)
    if parts.len() > 1 {
      let result = parts.first()
      for i in range(1, parts.len()) {
        result += strong(name) + parts.at(i)
      }
      return result
    }
  }
  t
}

// Format a date range nicely
#let fmt-date(d) = {
  if d == none { return none }
  let s = str(d)
  s = s.replace(regex("(\\d{4})-(Present|\\d{4})"), m => m.captures.at(0) + "–" + m.captures.at(1))
  s = s.replace(" -- ", "–")
  s = s.replace("--", "–")
  s
}

// Filter items by twopage flag
#let filter-twopage(items) = {
  if not twopage { return items }
  items.filter(it => {
    if type(it) == dictionary {
      it.at("twopage", default: false) == true
    } else {
      true
    }
  })
}

// --------------------------------------------------
// Bibliography Helpers (Hayagriva YAML)
// --------------------------------------------------

// Format author list from Hayagriva entry
#let fmt-bib-authors(authors) = {
  if authors == none { return none }
  let author-list = if type(authors) == str { (authors,) } else { authors }
  let names = ()
  for a in author-list {
    let name = if type(a) == str {
      a
    } else if type(a) == dictionary {
      if a.at("given-name", default: none) != none {
        a.given-name + " " + a.at("name", default: "")
      } else {
        a.at("name", default: "")
      }
    } else {
      str(a)
    }
    if name.contains("Knaap") and (name.contains("Elijah") or name.contains("Eli") or name.contains("E.")) {
      name = strong(name)
    }
    names.push(name)
  }
  if names.len() == 1 {
    names.first()
  } else if names.len() == 2 {
    names.first() + " & " + names.last()
  } else {
    names.slice(0, names.len() - 1).join(", ") + ", & " + names.last()
  }
}

// Sanitize literal unicode escape sequences from Hayagriva YAML
#let sanitize-unicode(s) = {
  if s == none { return none }
  let t = str(s)
  t = t.replace("\\u0026", "&")
  t = t.replace("\\u2013", "–")
  t = t.replace("\\u2014", "—")
  t = t.replace("\\u2018", "'")
  t = t.replace("\\u2019", "'")
  t = t.replace("\\u201C", "\"")
  t = t.replace("\\u201D", "\"")
  t
}

// Format a single bibliography entry from Hayagriva data
#let fmt-bib-entry(key) = {
  let entry = bib.at(key, default: none)
  if entry == none { return "[" + key + "]" }

  let authors = fmt-bib-authors(entry.at("author", default: none))
  let title = entry.at("title", default: none)
  if type(title) == dictionary {
    if title.at("value", default: none) != none {
      title = title.value
    } else if title.at("short", default: none) != none {
      title = title.short
    } else {
      title = ""
    }
  }
  title = sanitize-unicode(str(title).replace("{", "").replace("}", ""))

  let date = entry.at("date", default: none)
  let year = if date != none {
    if type(date) == str {
      date.split("-").first()
    } else {
      str(date)
    }
  } else { "" }

  let parent = entry.at("parent", default: none)
  let journal = none
  let volume = none
  let issue = none
  let pages = none

  if parent != none {
    if type(parent) == dictionary {
      journal = parent.at("title", default: none)
      volume = parent.at("volume", default: none)
      issue = parent.at("issue", default: none)
    } else if type(parent) == array {
      for p in parent {
        if type(p) == dictionary {
          if journal == none { journal = p.at("title", default: none) }
          if volume == none { volume = p.at("volume", default: none) }
          if issue == none { issue = p.at("issue", default: none) }
        }
      }
    }
  }

  if volume == none { volume = entry.at("volume", default: none) }
  if issue == none { issue = entry.at("issue", default: none) }
  let page-range = entry.at("page-range", default: none)
  if page-range != none { pages = str(page-range) }

  let doi = none
  let serial = entry.at("serial-number", default: none)
  if serial != none and type(serial) == dictionary {
    doi = serial.at("doi", default: none)
  }

  let result = ()
  if authors != none { result.push(authors + ". ") }
  result.push("" + title + ". ")
  if journal != none {
    result.push(emph(sanitize-unicode(str(journal).replace("{", "").replace("}", ""))))
    if volume != none {
      result.push(" " + str(volume))
      if issue != none { result.push("(" + str(issue) + ")") }
    }
    if pages != none { result.push(": " + pages) }
    result.push(". ")
  }
  if year != "" { result.push(year + ". ") }
  if doi != none { result.push("DOI: " + link("https://doi.org/" + doi)[#doi]) }

  result.join("")
}

// Format an inline publication entry (no citekey)
#let pub-inline(pub) = {
  let parts = ()
  if pub.at("author", default: none) != none {
    parts.push(highlight-name(pub.author) + ", ")
  }
  if pub.at("title", default: none) != none {
    parts.push("\"" + pub.title + ".\" ")
  }
  if pub.at("journal", default: none) != none {
    let j = emph(pub.journal)
    if pub.at("journal_info", default: none) != none {
      j = j + ", " + pub.journal_info
    }
    parts.push(j + ". ")
  }
  if pub.at("date", default: none) != none {
    parts.push(fmt-date(pub.date) + ".")
  }
  if pub.at("description", default: none) != none {
    parts.push(" " + md-to-typst(pub.description) + ".")
  }
  parts.join("")
}

// --------------------------------------------------
// Initialize Resume
// --------------------------------------------------
#show: resume.with(
  paper: "us-letter",
  margin: (left: 0.95in, right: 0.95in, top: 0.9in, bottom: 0.9in),
  text-args: (
    font-family: "Alegreya",
    font-size: 10pt,
  ),
  heading-args: (
    font-family: "Roboto",
    level1-font-size: 20pt,
    level3-align: right,
  ),
  par-args: (
    leading: 0.55em,
    spacing: 1em,
  ),
  link-line-args: (
    stroke: 0.5pt + luma(200),
    offset: 2pt,
  ),
  col-args: (
    c1-len: col-cfg.c1-len,
    c2-len: col-cfg.c2-len,
    col-gutter: col-cfg.col-gutter,
  ),
  author-info: (
    name: data.name,
    primary-info: [
      #for line in data.address [
        #line #linebreak()
      ]
    ],
    secondary-info: [
      #if data.tel != none [
        #data.tel \
      ]
      #if data.email != none [
        #link("mailto:" + data.email)[#data.email] \
      ]
      #if data.www != none [
        #link("https://" + data.www)[#data.www] \
      ]
      #{
        let icons = ()
        if data.github != none {
          icons.push(link("https://github.com/" + data.github)[#github-icon()])
        }
        if data.scholar != none {
          icons.push(link("https://scholar.google.com/citations?user=" + data.scholar + "&hl=en")[#google-scholar-icon()])
        }
        if data.orcid != none {
          icons.push(link("https://orcid.org/" + data.orcid)[#orcid-icon()])
        }
        icons.join(" ")
      }
    ],
  ),
)

// ==================================================
// DOCUMENT CONTENT
// ==================================================

// --------------------------------------------------
// Academic Appointments
// --------------------------------------------------
== Academic Appointments

#for appt in data.appointment [
  #employment-head(smallcaps(appt.place), appt.at("location", default: ""))
  #for item in appt.info [
    #meta-entry(
      fmt-date(item.date),
      [#item.position, #emph(item.dept)],
      [],
      c2-text-args: (weight: "regular"),
    )
  ]
]

// --------------------------------------------------
// Editorial Appointments
// --------------------------------------------------
== Editorial Appointments

#let editorial-filtered = filter-twopage(data.editorial)
#meta-entry-item-list(
  c2-text-args: (weight: "regular"),
  ..editorial-filtered.map(ed => (
    c1: fmt-date(ed.date),
    c2: [#ed.journal — #ed.role],
  )),
)

// --------------------------------------------------
// Education
// --------------------------------------------------
== Education

#for ed in data.education [
  #employment-head(smallcaps(ed.place), ed.at("location", default: ""))
  #meta-entry(
    str(ed.date),
    [#ed.degree in #ed.at("field", default: ed.place)#if ed.specialty != none [, #emph(ed.specialty)]],
    [],
    c2-text-args: (weight: "regular"),
  )
]

// --------------------------------------------------
// Publications
// --------------------------------------------------
== Publications

// --- Books ---
#let books = data.publication.filter(p => p.at("book", default: false) == true)
#let books-filtered = filter-twopage(books)

#if books-filtered.len() > 0 [
  === Books
  #for (i, pub) in books-filtered.enumerate() [
    #par(hanging-indent: 2.5em)[
      #set text(size: 9.5pt)
      #strong("B" + str(i + 1) + " ")
      #if pub.at("citekey", default: none) != none [
        #fmt-bib-entry(pub.citekey)
      ] else [
        #pub-inline(pub)
      ]
    ]
    #v(0.2em)
  ]
]

// --- Peer-Reviewed Journal Articles & Book Chapters ---
#let academic = data.publication.filter(p => {
  let is-manuscript = p.at("manuscript", default: false) == true
  let is-book = p.at("book", default: false) == true
  let is-report = p.at("report", default: false) == true
  let is-academic = p.at("academic", default: false) == true
  not is-manuscript and not is-book and not is-report and (is-academic or p.at("citekey", default: none) != none)
})
#let academic-filtered = filter-twopage(academic)

#if academic-filtered.len() > 0 [
  === Peer-Reviewed Journal Articles \& Book Chapters
  #for (i, pub) in academic-filtered.enumerate() [
    #par(hanging-indent: 2.5em)[
      #set text(size: 9.5pt)
      #strong("J" + str(i + 1) + " ")
      #if pub.at("citekey", default: none) != none [
        #fmt-bib-entry(pub.citekey)
      ] else [
        #pub-inline(pub)
      ]
    ]
    #v(0.2em)
  ]
]

// --- Technical Reports ---
#let reports = data.publication.filter(p => p.at("report", default: false) == true)
#let reports-filtered = filter-twopage(reports)

#if reports-filtered.len() > 0 [
  === Technical Reports
  #for (i, pub) in reports-filtered.enumerate() [
    #par(hanging-indent: 2.5em)[
      #set text(size: 9.5pt)
      #strong("R" + str(i + 1) + " ")
      #if pub.at("citekey", default: none) != none [
        #fmt-bib-entry(pub.citekey)
      ] else [
        #pub-inline(pub)
      ]
    ]
    #v(0.2em)
  ]
]

// --- Software ---
#let software = data.software
#let software-filtered = filter-twopage(software)

#if software-filtered.len() > 0 [
  === Software
  #for (i, pub) in software-filtered.enumerate() [
    #par(hanging-indent: 2.5em)[
      #set text(size: 9.5pt)
      #strong("S" + str(i + 1) + " ")
      #if pub.at("citekey", default: none) != none [
        #fmt-bib-entry(pub.citekey)
      ] else [
        #pub-inline(pub)
      ]
    ]
    #v(0.2em)
  ]
]

// --- Manuscripts in Progress / Under Review ---
#let manuscripts = data.publication.filter(p => p.at("manuscript", default: false) == true)
#let manuscripts-filtered = filter-twopage(manuscripts)

#if manuscripts-filtered.len() > 0 [
  === Manuscripts in Progress
  #for (i, pub) in manuscripts-filtered.enumerate() [
    #par(hanging-indent: 2.5em)[
      #set text(size: 9.5pt)
      #strong("M" + str(i + 1) + " ")
      #if pub.at("author", default: none) != none [
        #highlight-name(pub.author). 
      ]
      "#pub.title." #if pub.at("journal", default: none) != none [ #emph(pub.journal) ] #if pub.at("date", default: none) != none [, #fmt-date(pub.date)].
    ]
    #v(0.2em)
  ]
]

// --------------------------------------------------
// Grants
// --------------------------------------------------
== Grants

#meta-entry-item-list(
  c2-text-args: (weight: "regular"),
  ..data.grants.map(g => (
    c1: fmt-date(g.date),
    c2: [
      #md-to-typst(g.funder). \
      #g.title \
      #g.amount. #md-to-typst(g.role)
    ],
  )),
)

// --------------------------------------------------
// Invited Talks
// --------------------------------------------------
== Invited Talks

#let invited-filtered = filter-twopage(data.invited_talk)
#meta-entry-item-list(
  c2-text-args: (weight: "regular"),
  ..invited-filtered.map(t => (
    c1: fmt-date(t.date),
    c2: [
      "#flatten-yaml(t.title)." #if t.at("host", default: none) != none [ #flatten-yaml(t.host), ] #flatten-yaml(t.place).
    ],
  )),
)

// --------------------------------------------------
// Conference Talks
// --------------------------------------------------
== Conference Talks

#let conf-filtered = filter-twopage(data.conference)
#meta-entry-item-list(
  c2-text-args: (weight: "regular"),
  ..conf-filtered.map(t => (
    c1: fmt-date(t.date),
    c2: [
      #highlight-name(t.at("author", default: none)). "#flatten-yaml(t.title)." #flatten-yaml(t.host), #flatten-yaml(t.place).
    ],
  )),
)

// --------------------------------------------------
// Awards
// --------------------------------------------------
== Awards

#meta-entry-item-list(
  c2-text-args: (weight: "regular"),
  ..data.awards.map(a => (
    c1: str(a.date),
    c2: [#a.title],
    c3: [#a.giver],
  )),
)

// --------------------------------------------------
// Courses Taught
// --------------------------------------------------
== Courses Taught

#for inst in data.teaching [
  #employment-head(smallcaps(inst.institution), inst.at("location", default: ""))
  #for course in inst.courses [
    #meta-entry(
      str(course.date),
      [#md-to-typst(course.title)],
      [],
      c2-text-args: (weight: "regular"),
    )
  ]
]

// --------------------------------------------------
// Public History
// --------------------------------------------------
== Public History

#if data.at("public_history", default: none) != none [
  #for ph in data.public_history [
    #employment-head(ph.role, "")[
      #for gig in ph.gigs [
        #gig.item #fmt-date(gig.date). \
      ]
    ]
  ]
]

=== Selected Media Coverage
#if data.at("media_coverage", default: none) != none [
  #meta-entry-item-list(
    c2-text-args: (weight: "regular"),
    ..data.media_coverage.map(m => (
      c1: fmt-date(m.date),
      c2: [
        #if m.at("author", default: none) != none [
          #m.author. 
        ]
        "#m.title" — #emph(m.journal)
      ],
    )),
  )
]

// --------------------------------------------------
// Service
// --------------------------------------------------
== Service

#for s in data.service [
  === #s.type
  #if s.type == "Professional Memberships" or s.type == "Invited Reviewer" [
    #set text(size: 9.5pt)
    #s.gigs.filter(g => {
      if twopage { g.at("twopage", default: false) == true } else { true }
    }).map(g => g.item).join(", ").
  ] else [
    #meta-entry-item-list(
      c2-text-args: (weight: "regular"),
      ..s.gigs.filter(g => {
        if twopage { g.at("twopage", default: false) == true } else { true }
      }).map(g => (
        c2: [#md-to-typst(g.item)],
      )),
    )
  ]
]

// --------------------------------------------------
// Computing
// --------------------------------------------------
== Computing

#for c in data.competencies [
  === #c.type
  #for item in c.items [
    #par(hanging-indent: 0.5cm)[
      #set text(size: 9.5pt)
      #md-to-typst(item)
    ]
    #v(0.1em)
  ]
]

// --------------------------------------------------
// Footer
// --------------------------------------------------
#v(1fr)
#align(right)[
  #text(size: 7.5pt, fill: luma(40%))[
    Last updated #last-updated
  ]
]