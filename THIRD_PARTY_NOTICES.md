# Third-party notices

## Thamizha Tamil spelling dictionary

`Resources/Dictionaries/ta/ta.aff` and `ta.dic`, which Solmark installs into `~/Library/Spelling`.

- Authors: the Thamizha team (Ve. Elanjelian, Radhakrishnan, S. Muguntharaj, Vijay, Malathi Selvaraj, Suji, Sri Ramadoss and others).
- Source: <https://github.com/LibreOffice/dictionaries> (`ta_IN`), version 2025.05.10. Originally published as the Thamizha Solthiruthi add-on.
- Licence: Mozilla Public License 1.1. Full text in `Resources/Dictionaries/ta/LICENSE-MPL-1.1.txt`.
- Modified by Solmark. The changes are listed in `Resources/Dictionaries/ta/README.md`, and the source of the modified files is this repository.

## SCOWL English word list

`Resources/Dictionaries/en/english-words.txt`, which Solmark adds to the Tamil dictionary when "Accept English words too" is on.

- Made from the en_US and en_AU Hunspell dictionaries, version 2020.12.07, by Kevin Atkinson and others, from SCOWL (<http://wordlist.aspell.net>).
- Source: <https://github.com/LibreOffice/dictionaries> (`en`).
- Licence: SCOWL's permissive copyright notices, in full in `Resources/Dictionaries/en/LICENSE-SCOWL.txt`.
- Modified by Solmark: every word form the dictionaries accept is written out as a plain list by `scripts/prepare-english.py`. Forms with digits and words flagged as taboo or compound-only are left out.

Solmark uses no other third-party code. The app is built with Apple's own frameworks only.

Optional developer tools (not shipped in the app): `scripts/check-words.py` and `Tests/Dictionary/test_dictionary.py` use [spylls](https://github.com/zverok/spylls) (MPL 2.0), installed separately with pip.
