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


# Tamil and English together: the Tamil dictionary with the English word lists added, the way
# the app installs it when English is ticked.
ENGLISH_ACCEPT = "see you at the meeting tomorrow colour color organise organize Hello don't children".split()
ENGLISH_SUGGEST = {"tomorow": "tomorrow", "recieve": "receive", "beleive": "believe"}
ENGLISH_TRY = "esianrtolcdugmphbyfvkwzxqjESIANRTOLCDUGMPHBYFVKWZXQJ'"


def test_with_english() -> None:
    import tempfile

    for code in ("en_US", "en_GB"):
        folder = ROOT / "Resources" / "Dictionaries" / code
        words = (folder / "words.txt").read_text(encoding="utf-8").splitlines()
        check(len(words) > 100_000, f"{code}/words.txt has only {len(words)} words")
        check(all(w and not w[0].isdigit() for w in words), f"{code}/words.txt has empty lines or numbers")
        check(re.fullmatch(r"\d{4}\.\d{2}\.\d{2}\n", (folder / "VERSION").read_text()) is not None,
              f"{code}/VERSION is malformed")

    aff_lines = (FOLDER / "ta.aff").read_text(encoding="utf-8").split("\n")
    for i, line in enumerate(aff_lines):
        if line.startswith("TRY "):
            aff_lines[i] = line + "".join(c for c in ENGLISH_TRY if c not in line[4:])
    entries = [l for l in (FOLDER / "ta.dic").read_text(encoding="utf-8").splitlines()[1:] if l]
    stems = {e.split("/")[0] for e in entries}
    for code in ("en_US", "en_GB"):
        for word in (ROOT / "Resources" / "Dictionaries" / code / "words.txt").read_text(encoding="utf-8").splitlines():
            if word not in stems:
                stems.add(word)
                entries.append(word)
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp) / "ta.aff").write_text("\n".join(aff_lines), encoding="utf-8")
        (Path(tmp) / "ta.dic").write_text(f"{len(entries)}\n" + "\n".join(entries) + "\n", encoding="utf-8")
        d = Dictionary.from_files(str(Path(tmp) / "ta"))
        for word in ACCEPT + ENGLISH_ACCEPT:
            check(d.lookup(word), f"with English: rejects {word}")
        for wrong, right in {**SUGGEST, **ENGLISH_SUGGEST}.items():
            check(not d.lookup(wrong), f"with English: accepts the misspelling {wrong}")
            top = list(d.suggest(wrong))[:2]
            check(right in top, f"with English: {wrong}: expected {right} in the first two suggestions, got {top}")


if __name__ == "__main__":
    test_files()
    test_words()
    test_with_english()
    if failures:
        print("\n".join("✗ " + f for f in failures))
        sys.exit(1)
    print(f"✓ dictionary checks passed ({len(ACCEPT)} words, {len(SUGGEST)} misspellings), "
          f"and with English ({len(ENGLISH_ACCEPT)} words, {len(ENGLISH_SUGGEST)} misspellings)")
