# Solmark's English word list

`english-words.txt` is every word form accepted by the American (en_US) and Australian (en_AU) Hunspell dictionaries, written out one per line. Solmark adds it to the Tamil dictionary when **Accept English words too** is on, so English typed among Tamil isn't underlined. Having both lists means "color" and "colour", "organize" and "organise" all pass.

## Source

- **Dictionaries:** en_US and en_AU, version 2020.12.07, by Kevin Atkinson and others, made from SCOWL (<http://wordlist.aspell.net>).
- **Taken from:** the `en` folder of LibreOffice's dictionaries repository, <https://github.com/LibreOffice/dictionaries>.
- **Licence:** SCOWL's copyright notices, in [LICENSE-SCOWL.txt](LICENSE-SCOWL.txt). They allow use, copying, changes and redistribution, as long as the notices are kept.

## How it's made

`scripts/prepare-english.py` expands each word with its affix rules into plain word forms, since English and Tamil rules can't share one `.aff` file. It leaves out forms with digits (1st, 2nd) and words the dictionaries mark as taboo or compound-only, and checks a sample of the forms against Hunspell.

`VERSION` is the upstream version plus the first 8 characters of a SHA-256 of the list.

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/LibreOffice/dictionaries /tmp/lo
git -C /tmp/lo sparse-checkout set en
python3 scripts/prepare-english.py /tmp/lo/en      # needs: pip install spylls
python3 Tests/Dictionary/test_dictionary.py
```
