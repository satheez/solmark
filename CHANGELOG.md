# Changelog

All notable changes to Solmark. Versions follow [semantic versioning](https://semver.org).

## 0.2.0 – 2026-12-16

- **Check Tamil and English together.** macOS checks one spelling language at a time, so with Tamil chosen every English word was underlined. A new **Check English too** section on the Set Up page adds English (US), English (UK) or both to the Tamil dictionary, so mixed text is checked in both languages. Both are ticked at first; changes apply straight away.
- English typos get suggestions too: English letters are added to the dictionary's suggestion rules.
- **My Words** takes English words and names as well as Tamil.
- The Try It sample has an English sentence, and its count includes English words.
- Set Up now says to choose **Tamil** in the Spelling menu, since Automatic picks one language per paragraph.
- English word lists from SCOWL (en_US and en_GB, MIT and BSD licences), written out by `scripts/prepare-english.py`.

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
