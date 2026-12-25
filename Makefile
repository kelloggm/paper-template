# Put user-specific changes in your own Makefile.user.
# Make will silently continue if that file does not exist.
-include Makefile.user

NAME	:= paper

default: all

all: ${NAME}.pdf

.PRECIOUS: %.pdf
${NAME}.pdf: pdf-ignore-undefined
# Fail the build if there are undefined references or citations.
	@ ! grep "Warning: There were undefined references." "${NAME}.log"
	@ ! grep "Warning: There were undefined citations." "${NAME}.log"

.PHONY: pdf-ignore-undefined
pdf-ignore-undefined: plume-bib-update
	latexmk -bibtex -pdf -shell-escape -synctex=1 -f -interaction=nonstopmode "${NAME}.tex"

.PHONY: notodos
notodos: ${NAME}-notodos.pdf
${NAME}-notodos.pdf: pdf-ignore-undefined
	pdflatex -shell-escape "\def\notodocomments{}\input{${NAME}}"
	pdflatex -shell-escape "\def\notodocomments{}\input{${NAME}}"
	cp -pf ${NAME}.pdf $@

.PHONY: long
long: ${NAME}-long.pdf
${NAME}-long.pdf: pdf-ignore-undefined
	pdflatex -shell-escape "\def\createlongversion{}\input{${NAME}}"
	pdflatex -shell-escape "\def\createlongversion{}\input{${NAME}}"
	cp -pf ${NAME}.pdf $@

.PHONY: long-notodos
long-notodos: ${NAME}-long-notodos.pdf
${NAME}-long-notodos.pdf: pdf-ignore-undefined
	pdflatex -shell-escape "\def\createlongversion{}\def\notodocomments{}\input{${NAME}}"
	pdflatex -shell-escape "\def\createlongversion{}\def\notodocomments{}\input{${NAME}}"
	cp -pf ${NAME}.pdf $@

# You will upload onefile.zip to the publisher website after acceptance.
onefile.zip: onefile.tex
	zip onefile.zip onefile.tex acmart.cls ACM-Reference-Format.bst
# The latex-process-inputs program is part of https://github.com/plume-lib/plume-scripts,
# which is a collection of useful scripts. I recommend adding it to your PATH.
.PHONY: onefile.tex
onefile.tex:
	latex-process-inputs ${NAME}.tex > onefile.tex

# This target creates:
#   https://homes.cs.washington.edu/~mernst/tmp678/${NAME}.pdf
web: ${NAME}-notodos.pdf
	cp -pf $^ ${HOME}/public_html/tmp678/${NAME}.pdf

view: ${NAME}.pdf
	open $<

# Formatting is done by latexindent, using the settings in latexindent.yaml.
# Only prose files are formatted, not the preamble or macro definitions.
LATEXINDENT ?= latexindent
LATEXINDENT_FLAGS ?= -m -rv -l=latexindent.yaml -g=/dev/null
FORMAT_FILES ?= $(filter-out ${NAME}.tex paper-ieee.tex macros.tex onefile.tex, $(wildcard *.tex)) $(wildcard tables/*.tex)

# Reformat the prose files in place.
.PHONY: format
format:
	@for file in ${FORMAT_FILES}; do \
	  ${LATEXINDENT} ${LATEXINDENT_FLAGS} "$$file" > "$$file.fmt" \
	    || { rm -f "$$file.fmt"; echo "latexindent failed on $$file"; exit 1; }; \
	  if cmp -s "$$file" "$$file.fmt"; then rm -f "$$file.fmt"; \
	  else mv "$$file.fmt" "$$file"; echo "reformatted $$file"; fi; \
	done

# Show what `make format` would change, and fail if it would change anything.
.PHONY: format-check
format-check:
	@status=0; for file in ${FORMAT_FILES}; do \
	  ${LATEXINDENT} ${LATEXINDENT_FLAGS} "$$file" > "$$file.fmt" \
	    || { rm -f "$$file.fmt"; echo "latexindent failed on $$file"; exit 1; }; \
	  diff -u "$$file" "$$file.fmt" || status=1; \
	  rm -f "$$file.fmt"; \
	done; exit $$status

# Linting is done by badness (https://badness.dev), using the settings in
# badness.toml. Use `badness lint` only; `badness format` undoes `make format`.
BADNESS ?= badness
.PHONY: lint
lint:
	${BADNESS} lint .

# Choices: aspell, ispell, hunspell
# SPELLCHECK_I ?= aspell check
# SPELLCHECK_B ?= aspell list
SPELLCHECK_I ?= hunspell -p .local-dict.txt
SPELLCHECK_B ?= hunspell -l -p .local-dict.txt
spell:
	@echo 'Use `make spelli` or `make spellb` for interactive or batch spell-checking.'
spellcheck-interactive spell-interactive spelli:
	for file in `latex-process-inputs --list ${NAME}.tex`; do \
          ${SPELLCHECK_I} -t $$file; \
        done
	@sort -o .local-dict.txt .local-dict.txt
spellcheck-batch spell-batch spellb:
	rm -rf misspelled-words.txt
	for file in `latex-process-inputs --list ${NAME}.tex`; do \
          cat $$file | ${SPELLCHECK_B} -t | sort -u >> misspelled-words.txt; \
        done
	@sort -o .local-dict.txt .local-dict.txt
	@sort -u misspelled-words.txt
	@[ ! -s misspelled-words.txt ]

# Count words in the abstract, which some conferences limit.
abs-words:
	grep -v 'Abstract' abstract.tex | egrep -v '^%' | wc -w

# Choose between either "plume-bib-update" (to clone plume-bib)
# or "plume-bib-copy" (to copy plume-bib's contents).

plume-bib:
ifdef PLUMEBIB
	ln -s ${PLUMEBIB} $@
else
	git clone --depth=1 https://github.com/mernst/plume-bib.git
endif
.PHONY: plume-bib-update
# Even if the plume-bib-update target fails, it does not terminate the make job.
# However, to skip it, invoke make as:  make NOGIT=1 ...
plume-bib-update: plume-bib
ifndef NOGIT
ifneq (,$(wildcard plume-bib/.git))
	-(cd plume-bib && GIT_TERMINAL_PROMPT=0 git pull && make)
endif
endif

plume-bib-copy:
	rm -f master.zip
	wget https://github.com/mernst/plume-bib/archive/refs/heads/master.zip
	rm -rf plume-bib-master
	unzip master.zip
	rm -rf plume-bib
	mv plume-bib-master plume-bib
	touch .gitignore
	sed -i 's/^plume-bib$$/# plume-bib/' .gitignore
	rm -f master.zip

.PHONY: tags
TAGS: tags
tags:
	etags `latex-process-inputs -list ${NAME}.tex`

clean:
	latexmk -C "${NAME}.tex"
