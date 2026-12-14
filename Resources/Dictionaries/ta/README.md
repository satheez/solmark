# Solmark's Tamil dictionary

`ta.aff` and `ta.dic` are a Hunspell dictionary that Solmark copies into `~/Library/Spelling`, where macOS's spell checker reads it.

## Source

- **Dictionary:** Thamizha Solthiruthi Tamil spelling dictionary, by the Thamizha team. Started in 2004 by Ve. Elanjelian, Radhakrishnan, S. Muguntharaj and Vijay, revived in 2009 by Malathi Selvaraj, Suji and Sri Ramadoss, with thanks to Kevin Scannell, László Németh and N. Deivasundram.
- **Taken from:** the `ta_IN` folder of LibreOffice's dictionaries repository, <https://github.com/LibreOffice/dictionaries>, version 2025.05.10.
- **Licence:** Mozilla Public License 1.1, in [LICENSE-MPL-1.1.txt](LICENSE-MPL-1.1.txt). `ta.aff` and `ta.dic` stay under that licence. The rest of Solmark is MIT.

## Changes made by Solmark

`scripts/prepare-dictionary.py` makes these changes, every time, from the upstream files. The MPL asks for modifications to be described, and this is that description.

1. Removed the byte-order marks at the start of the files and of some lines.
2. Converted everything to composed Unicode (NFC).
3. Fixed two affix groups that declared the wrong number of rules: `SFX D` (13, really 14) and `SFX v` (4, really 5). Hunspell stops reading a group after the declared number, so the last rule of each was lost.
4. Added suggestion rules (`REP`) for letters Tamil writers often mix up: ழ/ள/ல, ந/ன/ண, ர/ற and ன்ன/ண்ண.
5. Dropped 69 entries containing characters other than Tamil letters (stray quote marks, Latin letters) and 18 exact duplicates.
6. Removed the misspellings listed in [remove-words.txt](remove-words.txt).
7. Added the everyday words listed in [extra-words.txt](extra-words.txt) that upstream lacks.

The two `.txt` lists are Solmark's own and are MIT-licensed.

`VERSION` is the upstream version plus the first 8 characters of a SHA-256 of the finished files, so any change gives a new version and Solmark updates the installed copy.

## Updating

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/LibreOffice/dictionaries /tmp/lo
git -C /tmp/lo sparse-checkout set ta_IN
python3 scripts/prepare-dictionary.py /tmp/lo/ta_IN
python3 Tests/Dictionary/test_dictionary.py      # needs: pip install spylls
```

To add or remove words, edit `extra-words.txt` or `remove-words.txt` and run the same two commands.
