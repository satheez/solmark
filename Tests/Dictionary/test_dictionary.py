#!/usr/bin/env python3
"""Checks the bundled Tamil dictionary. Run from the repository folder:

    pip install spylls
    python3 Tests/Dictionary/test_dictionary.py

Fails if the files are malformed, if a known misspelling is accepted, if a common word is
rejected, or if a common mistake no longer gets the right first-choice suggestion.
"""
import re
import sys
import unicodedata
from pathlib import Path

from spylls.hunspell import Dictionary

ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "Resources" / "Dictionaries" / "ta"

# Everyday words that must be accepted.
ACCEPT = """
வணக்கம் நன்றி தமிழ் அம்மா அப்பா நான் நீங்கள் அவன் அவள் அவர்கள் இன்று நேற்று நாளை
மழை பள்ளி பள்ளிக்கு கடல் தண்ணீர் கொண்டு புத்தகங்கள் கணினி இலங்கை யாழ்ப்பாணம் ஆசிரியர்
""".split()

# Misspellings that must get a red underline, with the suggestion that should come first
# or second (macOS shows several, so the right one must be near the top).
SUGGEST = {
    "தமில்": "தமிழ்",
    "வனக்கம்": "வணக்கம்",
    "நன்ரி": "நன்றி",
    "மளை": "மழை",
    "தன்னீர்": "தண்ணீர்",
    "கொன்டு": "கொண்டு",
    "பல்ளி": "பள்ளி",
    "கடள்": "கடல்",
    "நன்பர்கள்": "நண்பர்கள்",
}

failures = []


def check(condition: bool, message: str) -> None:
    if not condition:
        failures.append(message)


def test_files() -> None:
    aff = (FOLDER / "ta.aff").read_text(encoding="utf-8")
    dic = (FOLDER / "ta.dic").read_text(encoding="utf-8")
    check("﻿" not in aff and "﻿" not in dic, "byte-order mark left in the files")
    check(aff == unicodedata.normalize("NFC", aff), "ta.aff isn't NFC")
    check(dic == unicodedata.normalize("NFC", dic), "ta.dic isn't NFC")
    lines = dic.splitlines()
    check(lines[0].isdigit() and int(lines[0]) == len(lines) - 1, "ta.dic count line is wrong")
    check(re.fullmatch(r"\S+-[0-9a-f]{8}\n", (FOLDER / "VERSION").read_text()) is not None, "VERSION is malformed")

    # Every affix group declares the number of rules it really has.
    header, declared, count = None, 0, 0
    for line in aff.splitlines() + ["END"]:
        parts = line.split()
        is_rule = len(parts) >= 4 and parts[0] in ("PFX", "SFX")
        if (is_rule and parts[2] in ("Y", "N") and parts[3].isdigit()) or line == "END":
            if header:
                check(declared == count, f"{header}: declares {declared} rules, has {count}")
            if line != "END":
                header, declared, count = f"{parts[0]} {parts[1]}", int(parts[3]), 0
        elif is_rule:
            count += 1
    reps = [l for l in aff.splitlines() if l.startswith("REP")]
    check(int(reps[0].split()[1]) == len(reps) - 1, "REP count is wrong")


def test_words() -> None:
    d = Dictionary.from_files(str(FOLDER / "ta"))
    for word in ACCEPT:
        check(d.lookup(word), f"rejects {word}")
    for wrong, right in SUGGEST.items():
        check(not d.lookup(wrong), f"accepts the misspelling {wrong}")
        top = list(d.suggest(wrong))[:2]
        check(right in top, f"{wrong}: expected {right} in the first two suggestions, got {top}")


if __name__ == "__main__":
    test_files()
    test_words()
    if failures:
        print("\n".join("✗ " + f for f in failures))
        sys.exit(1)
    print(f"✓ dictionary checks passed ({len(ACCEPT)} words, {len(SUGGEST)} misspellings)")
