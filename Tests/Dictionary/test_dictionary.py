#!/usr/bin/env python3
"""Checks the bundled Tamil dictionary, alone and with the English words added. Run from the repository folder:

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
ENGLISH = ROOT / "Resources" / "Dictionaries" / "en"

# With English on, these must be accepted too: both spellings, capitals, apostrophes.
ACCEPT_ENGLISH = """
hello Hello HELLO world colour color organise organize centre center don't don’t I'm
Monday email meeting tomorrow Colombo Lanka software
""".split()

# English misspellings stay underlined, and the fix comes first or second.
SUGGEST_ENGLISH = {
    "recieve": "receive",
    "tommorow": "tomorrow",
    "becuase": "because",
    "seperate": "separate",
}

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


def english_aff(aff: str) -> str:
    """The same change SolmarkCore's EnglishWords.aff(addingEnglishTo:) makes."""
    letters = "esianrtolcdugmphbyfvkwzxjqESIANRTOLCDUGMPHBYFVKWZXJQ'"
    lines = aff.split("\n")
    for i, line in enumerate(lines):
        if line.startswith("TRY "):
            lines[i] = line + "".join(c for c in letters if c not in line[4:])
    if not any(l.startswith("ICONV") for l in lines):
        at = next(i for i, l in enumerate(lines) if l.startswith("SET ")) + 1
        lines[at:at] = ["ICONV 1", "ICONV ’ '"]
    return "\n".join(lines)


def test_english() -> None:
    import tempfile

    words = [w for w in (ENGLISH / "english-words.txt").read_text(encoding="utf-8").splitlines() if w]
    check(len(words) > 100_000, f"only {len(words)} English words")
    check(all(re.fullmatch(r"[A-Za-z'\-]+", w) for w in words), "English list has characters other than letters")
    check(re.fullmatch(r"\S+-[0-9a-f]{8}\n", (ENGLISH / "VERSION").read_text()) is not None,
          "en/VERSION is malformed")

    dic = (FOLDER / "ta.dic").read_text(encoding="utf-8").splitlines()[1:]
    stems = {line.split("/")[0] for line in dic}
    combined = dic + [w for w in words if w not in stems]
    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp) / "ta"
        base.with_suffix(".aff").write_text(english_aff((FOLDER / "ta.aff").read_text(encoding="utf-8")),
                                            encoding="utf-8")
        base.with_suffix(".dic").write_text("\n".join([str(len(combined))] + combined) + "\n", encoding="utf-8")
        d = Dictionary.from_files(str(base))
        for word in ACCEPT + ACCEPT_ENGLISH:
            check(d.lookup(word), f"with English: rejects {word}")
        for wrong, right in list(SUGGEST.items()) + list(SUGGEST_ENGLISH.items()):
            check(not d.lookup(wrong), f"with English: accepts the misspelling {wrong}")
            top = list(d.suggest(wrong))[:2]
            check(right in top, f"with English: {wrong}: expected {right} in the first two suggestions, got {top}")


if __name__ == "__main__":
    test_files()
    test_words()
    test_english()
    if failures:
        print("\n".join("✗ " + f for f in failures))
        sys.exit(1)
    print(f"✓ dictionary checks passed ({len(ACCEPT) + len(ACCEPT_ENGLISH)} words, "
          f"{len(SUGGEST) + len(SUGGEST_ENGLISH)} misspellings, Tamil alone and with English)")
