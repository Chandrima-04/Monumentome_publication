# Contributing

Thanks for helping improve the Monumentome analysis code.

## Reporting problems

Open an issue using the templates. For a suspected error in a result, include the
figure/panel, what you expected, and how you checked it.

## Making a change

1. Branch from `develop` (or `main` if there is no `develop`).
2. Set up: `conda env create -f environment.yml && conda activate monumentome-figures`.
3. Make the change. Read [docs/developer-guide.md](docs/developer-guide.md) first,
   especially the rules on duplicated code and generated files.
4. Run `make check`. If you touched a notebook, also run `make figures` and inspect
   what changed (`git status`, `git diff --stat`). Restore the committed outputs
   with `make clean-render` unless the change is meant to update figures.
5. Commit with a [Conventional Commits](https://www.conventionalcommits.org/) message
   (`fix:`, `feat:`, `test:`, `docs:`, `ci:`, `build:`, `refactor:`).
6. Add a line to `CHANGELOG.md` under *Unreleased*.
7. Open a pull request and fill in the template.

## Changes to results

Any change that alters a number, sample set, statistical test or figure needs the
corresponding author's approval. State the before and after values in the pull
request. Re-rendered figures are committed in the same pull request only after
that approval.

## Review

The corresponding author reviews every pull request. CI must be green before merge.
