<p align="center">
  <img src="Resources/AppIcon.png" width="128" height="128" alt="Solmark icon">
</p>

<h1 align="center">Solmark</h1>

<p align="center">
  Tamil spell check for every Mac app. தமிழ் எழுத்துப்பிழை திருத்தம்.<br>
  Red underlines and suggestions for Tamil in Mail, Notes, Pages, TextEdit, Safari and more.<br>
  Free, small and private: no account, no tracking, no internet connection needed.
</p>

<p align="center">
  <a href="https://github.com/satheez/solmark/releases/latest"><img src="https://img.shields.io/github/v/release/satheez/solmark?label=download" alt="Latest release"></a>
  <a href="https://github.com/satheez/solmark/actions/workflows/ci.yml"><img src="https://github.com/satheez/solmark/actions/workflows/ci.yml/badge.svg" alt="Build"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Apple%20silicon%20%26%20Intel-universal-555" alt="Apple silicon and Intel">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-green" alt="MIT licence"></a>
</p>

> **Status:** early work in progress. The app builds and its tests pass, but Tamil underlines in other apps haven't been confirmed on a real Mac yet.

## Why Solmark

Macs check spelling in dozens of languages, but not Tamil. Type Tamil in Mail or Notes and every mistake goes through. Microsoft Office checks Tamil, but only inside Office, and browser add-ons only work inside the browser.

Solmark adds Tamil to the Mac's own spell checker. After one click, every app that checks spelling checks Tamil too, with the same red underlines and right-click suggestions you get for English.

- **Works everywhere.** Solmark doesn't check text itself. It gives macOS a Tamil dictionary, and macOS does the rest in every app.
- **Knows Tamil mix-ups.** Suggestions cover the letters Tamil writers mix up most: ழ ள ல, ந ன ண and ர ற. "மளை" suggests "மழை", "தன்னீர்" suggests "தண்ணீர்".
- **Your own words.** Add names, places and terms once, and no app underlines them again.
- **Safe to try.** Remove it with one click. A Tamil dictionary you already had is backed up and put back.
- **Private.** Everything stays on your Mac. Solmark makes no network connections.

## Install

Download the latest version from the [Releases page](https://github.com/satheez/solmark/releases/latest).

Needs **macOS 14 Sonoma or later**. Works on Apple silicon and Intel Macs.

1. Download `Solmark-<version>-mac.zip` and double-click it to unzip.
2. Drag **Solmark** into your **Applications** folder.
3. Open Solmark. macOS says it can't check the app for malicious software. Click **Done**.
4. Open **System Settings → Privacy & Security**, scroll down to the message about Solmark, and click **Open Anyway**. Confirm with your password or Touch ID. (On macOS 14 you can instead Control-click the app and choose **Open**.)

Solmark isn't signed with a paid Apple certificate, which is why step 4 is needed. The full source code is here, so you can also build it yourself.

If step 4 doesn't show **Open Anyway**, remove the download warning in Terminal instead:

```bash
xattr -dr com.apple.quarantine /Applications/Solmark.app
```

## Getting started

1. **Set Up → Install Tamil Spelling.** Solmark copies its Tamil dictionary into your Mac's Spelling folder.
2. **Turn it on.** Click **Open Keyboard Settings**. Under **Text Input**, click **Edit…**, open the **Spelling** menu and choose **Set Up…**. Tick Tamil (it may show as **ta** or **தமிழ்**) and click **Done**. Then pick **Automatic by Language**, or Tamil itself if Automatic doesn't use it. Quit and reopen the app you type in.
3. **Try It.** Solmark opens with a few sentences that have mistakes in them. Click **Check Spelling** to see what macOS finds, and click a suggestion to fix it.
4. **My Words.** Add words the dictionary doesn't know. They go into the dictionary straight away.

You only need Solmark open to install, update or change your words. The checking itself is done by macOS.

### If an app doesn't underline Tamil

- In that app, check **Edit → Spelling and Grammar → Check Spelling While Typing**.
- Click **Restart Spelling** in Solmark, then quit and reopen the app.
- If Tamil still isn't listed, restart your Mac and click **Check Again** in Solmark.
- Still nothing? Run `./scripts/diagnose-spelling.sh` from the source folder. It only reads, and prints what macOS's spell checker can see.
- Some apps, like Microsoft Word and Google Docs, use their own spell checker instead of the Mac's.

## How it works

macOS's spell checker reads Hunspell dictionaries (`.aff` and `.dic` files) from `~/Library/Spelling`, and offers each one as a spelling language in every app. An Apple engineer [describes this on Apple's developer forums](https://developer.apple.com/forums/thread/694877). Solmark:

1. ships a cleaned-up copy of the open **Thamizha** Tamil dictionary, about 83,600 entries plus affix rules that build their inflected forms;
2. writes it to `~/Library/Spelling/ta.aff` and `ta.dic`, with your own words added, and marks the files as Solmark's so it never overwrites a dictionary it didn't install;
3. restarts macOS's spelling service (`killall AppleSpell`) so it reads the new files.

The dictionary is a fixed list plus rules, so it doesn't know every inflected form of every word. If a correct word is underlined, add it to **My Words**, and please [report it](https://github.com/satheez/solmark/issues) so it can go into everyone's dictionary.

### The dictionary

The Tamil word list and rules come from the Thamizha Solthiruthi project, by the Thamizha team, under the Mozilla Public License 1.1. Solmark fixes two broken rule groups in it, adds everyday words it was missing and suggestion rules for common letter mix-ups, and removes a few misspellings that had crept in. [Resources/Dictionaries/ta/README.md](Resources/Dictionaries/ta/README.md) lists every change and how to rebuild it.

To find words worth adding, run any Tamil text through the checker, no Mac needed:

```bash
pip install spylls
python3 scripts/check-words.py some-tamil-text.txt
```

## Privacy

Solmark has no account, no analytics and no update checks, and it makes no network connections. It writes two files to `~/Library/Spelling` and keeps your word list in `~/Library/Application Support/Solmark`. It never needs an administrator password.

## Build from source

Needs macOS 14 or later and Xcode 15.3 or later (or the Command Line Tools with Swift 5.10).

```bash
git clone https://github.com/satheez/solmark.git
cd solmark
./scripts/build-app.sh --install    # builds Solmark.app and copies it to /Applications
```

Other commands:

```bash
swift test                                   # unit tests for the core logic
swift scripts/system-spellcheck.swift        # asks macOS's spell checker about Tamil words
python3 Tests/Dictionary/test_dictionary.py  # dictionary checks (pip install spylls)
./scripts/build-app.sh --universal           # Apple silicon + Intel
./scripts/build-app.sh --zip                 # also zip it into dist/
open Package.swift                           # develop in Xcode
```

To change the icon, edit `Resources/Logo.svg` and run `./scripts/make-icon.py` (needs `brew install librsvg`).

Every push is built and tested on GitHub. The build also tries macOS's own spell checker with the dictionary, but GitHub's Macs don't run the spelling service the way a signed-in Mac does, so that step is informational only. Whether macOS picks up the dictionary still needs checking on a real Mac: run `./scripts/build-app.sh --install`, press Install in Solmark, then run `swift scripts/system-spellcheck.swift`. Pushing a tag such as `v0.1.0` builds the release and creates a draft with the zip file and checksums.

### Project layout

```
Sources/SolmarkCore          Tamil text, Hunspell word lists, your words, installing (unit-tested)
Sources/Solmark/Engine       app state, bundled dictionary, checking with NSSpellChecker
Sources/Solmark/Views        Set Up, Try It, My Words, About
Resources/Dictionaries/ta    the Tamil dictionary, its licence and Solmark's word lists
Tests                        Swift unit tests and dictionary checks
scripts                      build-app.sh, prepare-dictionary.py, check-words.py, make-icon.py
.github/workflows            build and release workflows
```

## Plans

- Tamil labels for the app itself.
- More everyday words and inflected forms, found by running real Tamil text through `check-words.py`.
- Smarter suggestions through a macOS spelling service, for example hints for doubled consonants after words like அந்த and இந்த (sandhi).
- Sinhala, as a second dictionary.
- Windows, through its spell-checker provider interface.

## Contributing

Wrong underlines, missing words and ideas are welcome in [Issues](https://github.com/satheez/solmark/issues). For a security problem, see [SECURITY.md](SECURITY.md).

## Licence

The app is MIT. See [LICENSE](LICENSE). The Tamil dictionary is under the Mozilla Public License 1.1. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
