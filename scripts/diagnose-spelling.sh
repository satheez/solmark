#!/bin/bash
# Prints what macOS's spell checker can see, to find out why Tamil isn't offered.
# It only reads and prints: it changes nothing on your Mac.
# Run from the solmark folder: ./scripts/diagnose-spelling.sh
cd "$(dirname "$0")/.."

echo "== macOS"
sw_vers

for dir in "$HOME/Library/Spelling" "$HOME/Library/Group Containers/group.com.apple.AppleSpell/Library/Spelling"; do
  echo
  echo "== $dir"
  if [ -d "$dir" ]; then
    ls -la "$dir" 2>&1
    for f in "$dir"/ta.aff "$dir"/ta.dic; do
      [ -f "$f" ] && { echo "-- first 2 lines of $(basename "$f"):"; head -n 2 "$f" | cut -c1-120; }
    done
  else
    echo "(no such folder)"
  fi
done

echo
echo "== Extended attributes (quarantine) on the dictionary"
xattr -l "$HOME/Library/Spelling/ta.aff" "$HOME/Library/Spelling/ta.dic" 2>&1 || true

echo
echo "== Spelling service"
pgrep -lf AppleSpell || echo "AppleSpell isn't running right now"

echo
echo "== Spelling settings"
for key in NSPreferredSpellServerLanguage NSPreferredSpellServerVendors NSLanguages NSSpellCheckerAutomaticallyIdentifiesLanguages; do
  printf '%s: ' "$key"; defaults read -g "$key" 2>&1 | tr '\n' ' '; echo
done

echo
echo "== What macOS's spell checker says"
swift scripts/system-spellcheck.swift 2>&1 || true
