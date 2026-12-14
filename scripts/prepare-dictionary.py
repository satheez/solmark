#!/usr/bin/env python3
"""Builds Solmark's Tamil dictionary from the upstream Thamizha Hunspell files.

    python3 scripts/prepare-dictionary.py <folder with ta_IN.aff and ta_IN.dic>

Get the upstream folder from LibreOffice's dictionaries repository:

    git clone --depth 1 --filter=blob:none --sparse https://github.com/LibreOffice/dictionaries /tmp/lo
    git -C /tmp/lo sparse-checkout set ta_IN
    python3 scripts/prepare-dictionary.py /tmp/lo/ta_IN

Writes Resources/Dictionaries/ta/ta.aff, ta.dic and VERSION. The changes it makes are listed in
Resources/Dictionaries/ta/README.md, as the Mozilla Public License 1.1 asks.
"""
import hashlib
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Resources" / "Dictionaries" / "ta"

# Letters Tamil writers often mix up. Hunspell tries each swap when it makes suggestions,
# so "மளை" offers "மழை". Upstream already has ல↔ள, ன↔ண and some ர↔ற pairs.
EXTRA_REP = [
    ("ழ", "ள"), ("ள", "ழ"), ("ழ", "ல"), ("ல", "ழ"),
    ("ந", "ன"), ("ன", "ந"), ("ந", "ண"), ("ண", "ந"),
    ("ர", "ற"), ("ற", "ர"),
    ("ன்ன", "ண்ண"), ("ண்ண", "ன்ன"),
]

# Tamil letters, the zero-width joiners, and the hyphen used in a few compound words.
WORD = re.compile(r"^[஀-௿‌‍-]+$")


def read_lines(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8").replace("﻿", "")
    return [unicodedata.normalize("NFC", line.rstrip()) for line in text.splitlines()]


def prepare_aff(lines: list[str]) -> list[str]:
    out: list[str] = []
    header_index = None
    count = 0
    rep_index = None
    existing_rep: set[tuple[str, str]] = set()

    def close_group() -> None:
        if header_index is not None:
            parts = out[header_index].split()
            parts[3] = str(count)
            out[header_index] = " ".join(parts)

    for line in lines:
        parts = line.split()
        is_affix = len(parts) >= 4 and parts[0] in ("PFX", "SFX")
        if is_affix and parts[2] in ("Y", "N") and parts[3].isdigit():
            # A group header. Upstream declares the wrong number of rules for two
            # groups (SFX D and SFX v), so the real count is written back here.
            close_group()
            header_index, count = len(out), 0
        elif is_affix:
            count += 1
        elif parts[:1] == ["REP"] and len(parts) == 2:
            rep_index = len(out)
        elif parts[:1] == ["REP"] and len(parts) == 3:
            existing_rep.add((parts[1], parts[2]))
        out.append(line)
    close_group()

    if rep_index is None:
        raise SystemExit("ta_IN.aff has no REP table; upstream has changed, check by hand")
    new_rep = [pair for pair in EXTRA_REP if pair not in existing_rep]
    insert_at = rep_index + 1 + len(existing_rep)
    out[insert_at:insert_at] = [f"REP {a} {b}" for a, b in new_rep]
    out[rep_index] = f"REP {len(existing_rep) + len(new_rep)}"
    return out


def read_word_list(path: Path) -> list[str]:
    words = []
    for line in read_lines(path):
        line = line.split("#", 1)[0]
        for word in line.split():
            if not WORD.match(word):
                raise SystemExit(f"{path.name}: not a Tamil word: {word!r}")
            words.append(word)
    return words


def prepare_dic(lines: list[str], extra: list[str], remove: list[str]) -> tuple[list[str], dict[str, int]]:
    both = set(extra) & set(remove)
    if both:
        raise SystemExit(f"In both extra-words.txt and remove-words.txt: {' '.join(sorted(both))}")
    removed = set(remove)
    seen: set[str] = set()
    stems: set[str] = set()
    entries: list[str] = []
    stats = {"upstream": 0, "dropped": 0, "duplicates": 0, "removed": 0, "extra_added": 0}
    for line in lines[1:]:
        if not line:
            continue
        stats["upstream"] += 1
        stem = line.split("/", 1)[0]
        if not WORD.match(stem):
            stats["dropped"] += 1  # stray quote marks, Latin letters and the like
            continue
        if stem in removed:
            stats["removed"] += 1
            continue
        if line in seen:
            stats["duplicates"] += 1
            continue
        seen.add(line)
        stems.add(stem)
        entries.append(line)
    for word in extra:
        if word not in stems:
            stems.add(word)
            entries.append(word)
            stats["extra_added"] += 1
    return [str(len(entries))] + entries, stats


def main() -> None:
    if len(sys.argv) != 2:
        print(__doc__.strip())
        raise SystemExit(64)
    src = Path(sys.argv[1])
    aff = prepare_aff(read_lines(src / "ta_IN.aff"))
    extra = read_word_list(OUT / "extra-words.txt")
    remove = read_word_list(OUT / "remove-words.txt")
    dic, stats = prepare_dic(read_lines(src / "ta_IN.dic"), extra, remove)
    aff_text = "\n".join(aff) + "\n"
    dic_text = "\n".join(dic) + "\n"
    # Upstream version plus a short fingerprint of the result, so every change to the word
    # lists gives a new version and the app knows to update the installed copy.
    upstream = re.search(r'<version value="([^"]+)"', (src / "description.xml").read_text(encoding="utf-8"))
    digest = hashlib.sha256((aff_text + dic_text).encode("utf-8")).hexdigest()[:8]
    version = f"{upstream.group(1) if upstream else 'unknown'}-{digest}"
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "ta.aff").write_text(aff_text, encoding="utf-8")
    (OUT / "ta.dic").write_text(dic_text, encoding="utf-8")
    (OUT / "VERSION").write_text(version + "\n", encoding="utf-8")
    print(f"✓ {stats['upstream']} upstream entries, {stats['dropped']} dropped, "
          f"{stats['duplicates']} duplicates and {stats['removed']} misspellings removed, "
          f"{stats['extra_added']} extra words added")
    print(f"✓ {len(dic) - 1} entries in {OUT / 'ta.dic'}, version {version}")


if __name__ == "__main__":
    main()
