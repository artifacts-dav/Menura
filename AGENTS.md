# Agent guidelines

## Standards

Follow these standards in every change:

- **Interface:** the [GNOME Human Interface Guidelines](https://developer.gnome.org/hig/index.html).
  Layout, controls, wording, icons and keyboard shortcuts should look and behave like a GNOME/libadwaita app.
- **Commits:** [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/), for example
  `feat: add gapless playback` or `fix(alsa): reopen the card after a suspend`. Mark breaking changes with
  `!` and a `BREAKING CHANGE:` footer.
- **Branches:** [Conventional Branch](https://conventionalbranch.org/), for example `feature/gapless-playback`,
  `bugfix/alsa-resume` or `release/v0.2.0`. Use lowercase letters, digits and hyphens.

## Language

Write everything in English: code, identifiers, comments, tests, error messages, scripts, documentation
and commit messages. There are two exceptions:

- Translations, such as `src/i18n/es.blood` and the `[es]` / `xml:lang="es"` entries in `data/`.
- Test data that needs to be in another language or to contain non-ASCII text, for example to check
  accent folding, Latin-1/UTF-16 tags or translated strings.

## Blood

This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).
