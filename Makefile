HAYAGRIVA := $(HOME)/.cargo/bin/hayagriva

all: eknaap_cv.pdf

# Convert BibTeX to Hayagriva YAML for Typst bibliography
convertedbib.yml: knaap.bib
	$(HAYAGRIVA) knaap.bib > convertedbib.yml

# Full CV (all entries)
eknaap_cv.pdf: template.typ curriculum_vitae.yaml convertedbib.yml
	typst compile template.typ eknaap_cv.pdf

# Short CV (twopage entries only)
short: eknaap_cv_short.pdf

eknaap_cv_short.pdf: template.typ curriculum_vitae.yaml convertedbib.yml
	typst compile --input twopage=true template.typ eknaap_cv_short.pdf

clean:
	rm -f eknaap_cv.pdf eknaap_cv_short.pdf convertedbib.yml

.PHONY: all short clean
