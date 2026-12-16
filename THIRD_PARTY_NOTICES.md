# Third-party notices

## Thamizha Tamil spelling dictionary

`Resources/Dictionaries/ta/ta.aff` and `ta.dic`, which Solmark installs into `~/Library/Spelling`.

- Authors: the Thamizha team (Ve. Elanjelian, Radhakrishnan, S. Muguntharaj, Vijay, Malathi Selvaraj, Suji, Sri Ramadoss and others).
- Source: <https://github.com/LibreOffice/dictionaries> (`ta_IN`), version 2025.05.10. Originally published as the Thamizha Solthiruthi add-on.
- Licence: Mozilla Public License 1.1. Full text in `Resources/Dictionaries/ta/LICENSE-MPL-1.1.txt`.
- Modified by Solmark. The changes are listed in `Resources/Dictionaries/ta/README.md`, and the source of the modified files is this repository.

Solmark uses no other third-party code. The app is built with Apple's own frameworks only.

Optional developer tools (not shipped in the app): `scripts/check-words.py` and `Tests/Dictionary/test_dictionary.py` use [spylls](https://github.com/zverok/spylls) (MPL 2.0), installed separately with pip.


## English word lists (SCOWL)

`Resources/Dictionaries/en_US/words.txt` and `Resources/Dictionaries/en_GB/words.txt` are made from the en_US and en_GB-ise Hunspell dictionaries of SCOWL (Spell Checker Oriented Word Lists) by Kevin Atkinson and others, version 2020.12.07, as packaged in the npm packages `dictionary-en` 4.0.0 and `dictionary-en-gb` 3.0.0 by Titus Wormer. `scripts/prepare-english.py` writes out every word form the affix rules allow, leaving out numbers and words marked NOSUGGEST.

Licence: MIT AND BSD. The full copyright and licence text is in `Resources/Dictionaries/en_US/LICENSE.txt` and `Resources/Dictionaries/en_GB/LICENSE.txt`, and is included in the app.

Website: http://wordlist.aspell.net
