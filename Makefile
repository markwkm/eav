.PHONY: all autobuild clean

MAINMATTER = document.tex
NAME := $(shell sed -n -e "s/ /-/g; s/\\\\title{\(.*\)}/\L\1/p" $(MAINMATTER))

# xetex (or luatex) is required to use ariel
MYLATEX = xelatex

DOTFILES = eav-er-diagram.dot
IMAGES = eav-er-diagram.png

all: $(NAME).pdf $(NAME)-with-notes.pdf

%.png: %.dot Makefile
	dot -Tpng -Gdpi=300 -o $@ $<

$(NAME).pdf: slides.tex $(MAINMATTER) Makefile $(IMAGES) \
		$(patsubst %.gv, %.png, $(wildcard *.gv))
	TEXINPUTS=Templates:$$TEXINPUTS $(MYLATEX) -output-format=pdf \
			  -jobname=$(NAME) $<
	TEXINPUTS=Templates:$$TEXINPUTS $(MYLATEX) -output-format=pdf \
			  -jobname=$(NAME) $<
	-rm -f $(basename $@).aux $(basename $@).log $(basename $@).nav \
			$(basename $@).out $(basename $@).snm $(basename $@).toc

$(NAME)-with-notes.pdf: slides-with-notes.tex $(MAINMATTER) Makefile $(IMAGES) \
		$(patsubst %.gv, %.png, $(wildcard *.gv))
	TEXINPUTS=Templates:$$TEXINPUTS $(MYLATEX) -output-format=pdf \
			  -jobname=$(NAME)-with-notes $<
	TEXINPUTS=Templates:$$TEXINPUTS $(MYLATEX) -output-format=pdf \
			  -jobname=$(NAME)-with-notes $<
	-rm -f $(basename $@).aux $(basename $@).log $(basename $@).nav \
			$(basename $@).out $(basename $@).snm $(basename $@).toc

clean:
	-rm *.pdf
	-rm -f $(NAME).aux $(NAME).log $(NAME).nav $(NAME).out $(NAME).snm \
			$(NAME).toc
	-rm -f $(NAME)-with-notes.aux $(NAME)-with-notes.log \
			$(NAME)-with-notes.nav $(NAME)-with-notes.out \
			$(NAME)-with-notes.snm $(NAME)-with-notes.toc
	-rm -f eav-er-diagram.png

autobuild:
	while true; do \
			inotifywait -e modify .; \
			make; \
			done
