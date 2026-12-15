#!/usr/bin/env python3
"""Builds Solmark's English word list from the SCOWL-based Hunspell dictionaries.

Solmark adds these words to its Tamil dictionary (when "Accept English words" is on), so English
words typed among Tamil ones aren't underlined. The list is every word form of the American
(en_US) and Australian (en_AU) dictionaries, so both "color" and "colour" pass.

Usage:
    git clone --depth 1 --filter=blob:none --sparse https://github.com/LibreOffice/dictionaries /tmp/lo
    git -C /tmp/lo sparse-checkout set en
    python3 scripts/prepare-english.py /tmp/lo/en

Needs: pip install spylls
"""
import hashlib
import re
import sys
from pathlib import Path

from spylls.hunspell import Dictionary

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "Resources" / "Dictionaries" / "en"
VARIANTS = ["en_US", "en_AU"]
# Letters, apostrophes and hyphens inside a word. Forms with digits (1st, 2nd) are left out.
WORD = re.compile(r"^[A-Za-z]+(?:['\-][A-Za-z]+)*$")


def suffixed(stem, suffix):
    if not suffix.cond_regexp.search(stem):
        return None
    if suffix.strip:
        if not stem.endswith(suffix.strip):
            return None
        stem = stem[: -len(suffix.strip)]
    return stem + suffix.add


def prefixed(stem, prefix):
    if not prefix.cond_regexp.search(stem):
        return None
    if prefix.strip:
        if not stem.startswith(prefix.strip):
            return None
        stem = stem[len(prefix.strip):]
    return prefix.add + stem


def expand(aff, stem, flags):
    """Every form a stem and its flags allow: suffixes (and the suffixes they allow in turn),
    prefixes, and prefix + suffix where both rules allow it."""
    forms = set()
    if not aff.NEEDAFFIX or aff.NEEDAFFIX not in flags:
        forms.add(stem)
    suffixes = []  # (form, crossproduct)
    for flag in flags:
        for sfx in aff.SFX.get(flag, []):
            form = suffixed(stem, sfx)
            if form is None:
                continue
            suffixes.append((form, sfx.crossproduct))
            for flag2 in sfx.flags:
                for sfx2 in aff.SFX.get(flag2, []):
                    form2 = suffixed(form, sfx2)
                    if form2 is not None:
                        suffixes.append((form2, sfx.crossproduct and sfx2.crossproduct))
    forms.update(form for form, _ in suffixes)
    for flag in flags:
        for pfx in aff.PFX.get(flag, []):
            form = prefixed(stem, pfx)
            if form is None:
                continue
            forms.add(form)
            if pfx.crossproduct:
                for sform, cross in suffixes:
                    if cross:
                        pform = prefixed(sform, pfx)
                        if pform is not None:
                            forms.add(pform)
    return forms


def words_of(path):
    dictionary = Dictionary.from_files(str(path))
    aff = dictionary.aff
    skip = {f for f in (aff.ONLYINCOMPOUND, aff.FORBIDDENWORD, aff.NOSUGGEST) if f}
    words = set()
    for word in dictionary.dic.words:
        if word.flags & skip:
            continue
        for form in expand(aff, word.stem, word.flags):
            form = form.replace("’", "'")
            if WORD.match(form):
                words.add(form)
    return dictionary, words


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    source = Path(sys.argv[1])
    words = set()
    for variant in VARIANTS:
        dictionary, found = words_of(source / variant)
        # Every form must be one the dictionary itself accepts.
        wrong = [w for w in sorted(found)[::97] if not dictionary.lookup(w)]
        if wrong:
            sys.exit(f"{variant}: expansion made forms Hunspell rejects, such as {wrong[:10]}")
        print(f"{variant}: {len(found):,} word forms")
        words |= found

    ordered = sorted(words, key=lambda w: (w.lower(), w))
    text = "".join(w + "\n" for w in ordered)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "english-words.txt").write_text(text, encoding="utf-8")

    readme = (source / "README_en_US.txt").read_text(encoding="utf-8")
    version = re.search(r"^Version (\S+)", readme, re.M).group(1)
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()[:8]
    (OUT / "VERSION").write_text(f"{version}-{digest}\n", encoding="utf-8")
    start = readme.index("COPYRIGHT, SOURCES, and CREDITS:")
    end = readme.index("Build Date:")
    (OUT / "LICENSE-SCOWL.txt").write_text(
        "Solmark's English word list comes from the en_US and en_AU Hunspell dictionaries, which\n"
        "are made from SCOWL (http://wordlist.aspell.net). Their copyright notices follow, as\n"
        "given in README_en_US.txt.\n\n" + readme[start:end].rstrip() + "\n", encoding="utf-8")
    print(f"{len(ordered):,} English words, version {version}-{digest}")


if __name__ == "__main__":
    main()
