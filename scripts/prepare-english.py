#!/usr/bin/env python3
"""Makes the English word lists Solmark can add to the Tamil dictionary.

Solmark puts one dictionary in ~/Library/Spelling, so that Tamil and English can be checked
together when the Tamil spelling language is chosen. English words go into it as plain words
(no affix flags), because the Tamil .aff file's flags mean something else. This script turns
an English Hunspell dictionary into that plain list, with every form its affix rules allow
("walk" -> walk, walks, walked, walking, walker...).

    python3 scripts/prepare-english.py en_US path/to/index.aff path/to/index.dic
    python3 scripts/prepare-english.py en_GB path/to/index.aff path/to/index.dic

The dictionaries are SCOWL's (http://wordlist.aspell.net), from the npm packages
"dictionary-en" and "dictionary-en-gb" (MIT AND BSD). Writes
Resources/Dictionaries/<code>/words.txt, VERSION and LICENSE.txt (copied from the package's
license file, given as a fourth argument).

Left out: numbers and their endings (0th, 1st: those come from compound rules) and words the
dictionary marks NOSUGGEST (offensive words), so they are never offered as suggestions.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read_aff(path):
    rules = {}  # flag -> (kind, cross, [(strip, add, condition regex, extra flags)])
    nosuggest = None
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    i = 0
    while i < len(lines):
        parts = lines[i].split()
        if len(parts) >= 2 and parts[0] == "NOSUGGEST":
            nosuggest = parts[1]
        if len(parts) == 4 and parts[0] in ("PFX", "SFX") and parts[2] in ("Y", "N"):
            kind, flag, cross, count = parts[0], parts[1], parts[2] == "Y", int(parts[3])
            entries = []
            for line in lines[i + 1:i + 1 + count]:
                p = line.split()
                strip = "" if p[2] == "0" else p[2]
                add, _, extra = p[3].partition("/")
                add = "" if add == "0" else add
                cond = p[4] if len(p) > 4 else "."
                pattern = ("^" + cond) if kind == "PFX" else (cond + "$")
                entries.append((strip, add, re.compile(pattern), extra))
            rules[flag] = (kind, cross, entries)
            i += count
        i += 1
    return rules, nosuggest


def apply(rule_entries, kind, word):
    for strip, add, cond, extra in rule_entries:
        if not cond.search(word):
            continue
        if kind == "SFX":
            if strip and not word.endswith(strip):
                continue
            base = word[:len(word) - len(strip)] if strip else word
            yield base + add, extra
        else:
            if strip and not word.startswith(strip):
                continue
            base = word[len(strip):]
            yield add + base, extra


def expand(word, flags, rules):
    forms = {word}
    suffixed = []
    for flag in flags:
        if flag in rules and rules[flag][0] == "SFX":
            kind, cross, entries = rules[flag]
            for form, extra in apply(entries, "SFX", word):
                forms.add(form)
                suffixed.append((form, cross, extra))
                # A suffix can carry more suffix flags ("/S" after an ending).
                for flag2 in extra:
                    if flag2 in rules and rules[flag2][0] == "SFX":
                        for form2, _ in apply(rules[flag2][2], "SFX", form):
                            forms.add(form2)
    for flag in flags:
        if flag in rules and rules[flag][0] == "PFX":
            kind, cross, entries = rules[flag]
            for form, _ in apply(entries, "PFX", word):
                forms.add(form)
            if cross:
                for sform, scross, _ in suffixed:
                    if scross:
                        for form, _ in apply(entries, "PFX", sform):
                            forms.add(form)
    return forms


def main():
    if len(sys.argv) not in (4, 5):
        sys.exit(__doc__)
    code, aff, dic = sys.argv[1:4]
    rules, nosuggest = read_aff(aff)
    words = set()
    with open(dic, encoding="utf-8") as f:
        next(f)
        for line in f:
            line = line.strip()
            if not line:
                continue
            word, _, flags = line.partition("/")
            if nosuggest and nosuggest in flags:
                continue
            if word[0].isdigit():
                continue
            for form in expand(word, flags, rules):
                if form and not form[0].isdigit():
                    words.add(form)
    out = os.path.join(ROOT, "Resources", "Dictionaries", code)
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "words.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(sorted(words)) + "\n")
    version = "unknown"
    if len(sys.argv) == 5:
        with open(sys.argv[4], encoding="utf-8") as f:
            text = f.read()
        m = re.search(r"Version (\d{4}\.\d{2}\.\d{2})", text)
        if m:
            version = m.group(1)
        with open(os.path.join(out, "LICENSE.txt"), "w", encoding="utf-8") as f:
            f.write(text)
    with open(os.path.join(out, "VERSION"), "w") as f:
        f.write(version + "\n")
    print(f"{code}: {len(words)} words, SCOWL {version} -> {os.path.relpath(out, ROOT)}")


if __name__ == "__main__":
    main()
