# A template for research papers

This repository contains a template for research papers. The most important
parts are the `Makefile` (which contains a number of useful rules) and
`macros.tex` (which contains a number of useful macros, such as `\<`, that you
should familiarize yourself with and use as appropriate). The main file
(`paper.tex`) also includes commonly-used packages, such as `cleverref`.
[Optional linting and formatting](#linting-and-formatting) tools are also
available but not enabled by default.

## How to use

You can use this repository to create a new paper. To do so, follow these steps:

1. use GitHub to create a new, private copy of this repository (this is a
template repository).
Name it after the topic of the paper, with `-paper` appended to end. For
example, the RLC paper (FSE 2021) is `resource-leak-paper`. Call this new
name $NAME for the rest of these instructions.
2. run `sed -i "s/paper/$NAME/g" Makefile .gitignore` (on a Mac, this must be `gsed`)
    * To install `gsed` on macOS, you can run `brew install gnu-sed` if you use
      Homebrew.
3. run `git mv paper.tex $NAME.tex`
4. ensure that the resulting paper builds:  run `make`
5. commit your changes and start writing!

Do not add your experimental scripts or anything else that might need to go
into your paper's artifact to the paper repository. Generally, you want to
keep the paper repository private (no one else needs to see your todo
comments!), but you will eventually want to make the artifact repository
public (usually, it can be public from the start).

## Useful Makefile targets

Here are some of the useful commands in the `Makefile`:

* `make`: build the paper, `$NAME.pdf`
* `make $NAME-notodos.pdf`: build the paper with todos disabled (suitable for submission)
  * Alternatively: `make notodos`
* `make $NAME-long.pdf`: build the long version of the paper
   (including the text within `\iflongversion ... \fi`)
  * Alternatively: `make long`
* `make $NAME-long-notodos.pdf`: this will build the long version of the paper
   with todos disabled
  * Alternatively: `make long-notodos`
* `make view`: this will build the paper and then open it (using the
  system's `open` command) for viewing
* `make onefile.tex`: creates a single `.tex` file containing the paper,
  suitable for submission to the publisher's website (i.e., with comments
  removed, etc.)

## Useful LaTeX macros

Here are some of the most useful macros defined in `macros.tex`:

* `\<`: use this short macro for in-line code snippets, e.g., `\<@Nullable String>`
* `\trule`: use this macro for small type rules
* `\eg`, and `\ie` for common Latin phrases that are easy to mess up
* the `\researchquestions` environment for stylized research questions
* others

## Overleaf

Overleaf suppresses some errors, so we recommend that you also look at the
output of `make`.

By default, Overleaf will show you a PDF with broken citations.  You have
two options:

1. Make Overleaf produce correct citations.
   * Change one line in `Makefile` from `pdf-ignore-undefined:
     plume-bib-update` to `pdf-ignore-undefined:`.  That is, remove the
     use of `plume-bib-update`.
   * Periodically run `make copy-plume-bib` and commit and push the
     changes, including any files in the `plume-bib` subdirectory.  To make
     changes within the `plume-bib` subdirectory, please submit a pull
     request to <https://github.com/mernst/plume-bib>.

2. Ignore the problem when editing in Overleaf.  Run `make` in this
directory to generate a PDF with correct citations whenever needed.

## Linting and Formatting

Linting and formatting are not enabled by default for this repository.
Opinionated (i.e., possibly non-standard) configurations are committed for
[`badness`](https://badness.dev) and [`latexindent`](https://latexindentpl.readthedocs.io)
for linting and formatting, respectively.

### Requirements

- [`badness`](https://badness.dev/guide/installation)
- [`latexindent`](https://latexindentpl.readthedocs.io/en/latest/sec-appendices.html)
  - Though many TeX distributions come bundled with `latexindent`, additional Perl dependencies may
    be required.

### Relevant Files and Commands

- `make format-check`: show a diff of what `make format` would change, without changing any
  files. Fails if there is anything to change.
- `make format`: reformat the `.tex` files in place with latexindent (settings in
  [latexindent.yaml](./latexindent.yaml)) according to the following rules:
    - One sentence per line, with the rest of each sentence indented by two spaces.
    - Break the line after every comma, semicolon, and colon within a sentence.
    - Wrap lines over 80 columns.
    - Leave math, code, tables, and the arguments of commands such as `\cite` and `\url` alone.
- `make lint`: lint the paper with `badness` (settings in [badness.toml](./badness.toml)). To
  suppress a warning in one place, precede it with a comment:
  `% badness-lint skip RULE: REASON`.
