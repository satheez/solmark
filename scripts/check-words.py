#!/usr/bin/env python3
"""Checks Tamil text against Solmark's dictionary, without a Mac.

    pip install spylls                     # Hunspell in Python, free (MPL 2.0)
    python3 scripts/check-words.py my-text.txt

Lists every Tamil word the dictionary doesn't know, most frequent first, with suggestions.
Useful for finding real words to add to Resources/Dictionaries/ta/extra-words.txt. Check each
one: a misspelling added there stops being underlined for everyone.
"""
import re
import sys
from collections import Counter
from pathlib import Path

try:
    from spylls.hunspell import Dictionary
except ImportError:
    raise SystemExit("Needs spylls: pip install spylls")

ROOT = Path(__file__).resolve().parent.parent
WORD = re.compile(r"[஀-௥‌‍]+")


def main() -> None:
    if len(sys.argv) != 2:
        print(__doc__.strip())
        raise SystemExit(64)
    dictionary = Dictionary.from_files(str(ROOT / "Resources" / "Dictionaries" / "ta" / "ta"))
    text = Path(sys.argv[1]).read_text(encoding="utf-8")
    words = Counter(WORD.findall(text))
    unknown = Counter({w: n for w, n in words.items() if not dictionary.lookup(w)})
    total = sum(words.values())
    known = total - sum(unknown.values())
    print(f"{known} of {total} Tamil words known ({100 * known / max(total, 1):.0f}%), "
          f"{len(unknown)} different unknown words\n")
    for word, count in unknown.most_common():
        suggestions = ", ".join(list(dictionary.suggest(word))[:4])
        print(f"{count:5}  {word}  →  {suggestions or '(no suggestions)'}")


if __name__ == "__main__":
    main()
