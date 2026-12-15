# Changelog

All notable changes to Solmark. Versions follow [semantic versioning](https://semver.org).

## Unreleased

- English words are accepted too, so English typed among Tamil isn't underlined, even when Tamil is the Mac's only spelling language. About 127,000 words with American and British spellings, from SCOWL. On by default, with a switch on the Set Up page. Misspelled English words still get suggestions.
- Set Up now suggests choosing Tamil in the Spelling menu, which checks both languages.

## 0.1.0 – 2026-12-14

The first version.

- Installs a Tamil dictionary into macOS's own spell checker, so every app that checks spelling checks Tamil.
- Tamil dictionary based on Thamizha Solthiruthi (MPL 1.1), with two broken rule groups fixed, everyday words added, common misspellings removed, and suggestions for ழ ள ல, ந ன ண and ர ற mix-ups.
- Set Up page with install, update, remove and restart, and steps to turn Tamil on in Keyboard settings.
- Try It page that checks text with macOS's spell checker and lets you click a suggestion.
- My Words: your own words, added to the dictionary straight away.
- Also copies the dictionary into the spelling service's own folder in Group Containers, where recent macOS versions may look.
- Checks whether macOS lists Tamil in a fresh process, so the Set Up page sees a dictionary macOS loaded after Solmark started.
- `scripts/diagnose-spelling.sh`, a read-only report of what macOS's spell checker can see.
- Backs up any Tamil dictionary that was already there, and puts it back on removal.
- macOS 14 or later, Apple silicon and Intel.
