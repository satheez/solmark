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
  Website: <a href="https://satheez.dev/apps/solmark/">https://satheez.dev/apps/solmark/</a>
</p>

<p align="center">
  <a href="https://github.com/satheez/solmark/releases/latest"><img src="https://img.shields.io/github/v/release/satheez/solmark?label=download" alt="Latest release"></a>
  <a href="https://github.com/satheez/solmark/actions/workflows/ci.yml"><img src="https://github.com/satheez/solmark/actions/workflows/ci.yml/badge.svg" alt="Build"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/Apple%20silicon%20%26%20Intel-universal-555" alt="Apple silicon and Intel">
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-green" alt="MIT licence"></a>
</p>

<p align="center">
  <img src="docs/screenshots/set-up.png" width="720" alt="Solmark's Set Up page, with the Install Tamil Spelling button and the choice of English to check too">
</p>

## Why Solmark

Macs check spelling in dozens of languages, but not Tamil. Type Tamil in Mail or Notes and every mistake goes through. Microsoft Office checks Tamil, but only inside Office, and browser add-ons only work inside the browser.

Solmark adds Tamil to the Mac's own spell checker. After a one-time setup, every app that checks spelling checks Tamil too, with the same red underlines and right-click suggestions you get for English.

- **Works everywhere.** Solmark doesn't check text itself. It gives macOS a Tamil dictionary, and macOS does the rest in every app.
- **Tamil and English together.** macOS checks one spelling language at a time, so with Tamil chosen every English word would be underlined. Solmark can add English (US, UK or both) to its Tamil dictionary, so text that mixes Tamil and English is checked in both.
- **Knows Tamil mix-ups.** Suggestions cover the letters Tamil writers mix up most: ழ ள ல, ந ன ண and ர ற. "மளை" suggests "மழை", "தன்னீர்" suggests "தண்ணீர்".
- **Your own words.** Add names, places and terms once, and no app underlines them again.
- **Safe to try.** Remove it with one click. A Tamil dictionary you already had is backed up and put back.
- **Private.** Everything stays on your Mac. Solmark makes no network connections.

## Install

Download the latest version from the [Releases page](https://github.com/satheez/solmark/releases/latest), or install it with [Homebrew](https://brew.sh):

```bash
brew install --cask satheez/tap/solmark
```

With Homebrew, carry on from step 3 below.

Needs **macOS 14 Sonoma or later**. Works on Apple silicon and Intel Macs.

1. Download `Solmark-<version>-mac.zip` and double-click it to unzip.
2. Drag **Solmark** into your **Applications** folder.
3. Open Solmark. macOS says it can't check the app for malicious software. Click **Done**.
4. Open **System Settings → Privacy & Security**, scroll down to the message about Solmark, and click **Open Anyway**. Confirm with your password or Touch ID. (On macOS 14 you can instead Control-click the app and choose **Open**.)

Solmark isn't signed with a paid Apple certificate, which is why step 4 is needed. The full source code is here, so you can also [build it yourself](#build-from-source).

If step 4 doesn't show **Open Anyway**, remove the download warning in Terminal instead:

```bash
xattr -dr com.apple.quarantine /Applications/Solmark.app
```

## How to use it

### 1. Install the Tamil dictionary (once)

Open Solmark. On the **Set Up** page, click **Install Tamil Spelling**. Solmark copies its Tamil dictionary, about 83,000 words, into your Mac's spelling folder.

Under **Check English too**, tick the English you write: **English (US)** (color, organize), **English (UK)** (colour, organise), or both to accept either spelling. Both are ticked at first. Solmark adds about 124,000 English words to the Tamil dictionary, so with Tamil chosen, English words in the same text are checked instead of all being underlined. Untick both to check Tamil only. Changes apply straight away.

### 2. Turn Tamil on (once)

1. Click **Open Keyboard Settings** in Solmark (or open **System Settings → Keyboard**).
2. Under **Text Input**, click **Edit…** next to Input Sources.
3. Open the **Spelling** menu and choose **Set Up…**.
4. Tick **Tamil** (it may show as **ta** or **தமிழ்**) and click **Done**.
5. In the same **Spelling** menu, choose **Tamil**. With English ticked in Solmark, this checks Tamil and English together. (**Automatic by Language** works too, but it picks one language per paragraph, so in mixed text one of the two gets underlined.)
6. Quit and reopen the apps you type in.

Back in Solmark, the Set Up page says **macOS lists Tamil as a spelling language**. If it doesn't, click **Check Again**, or restart your Mac and look again.

### 3. Write Tamil in any app

Type Tamil in Mail, Notes, Pages, TextEdit, Messages, Safari or any other app that checks spelling.

- **Red underline:** the word isn't in the dictionary.
- **Fix it:** Control-click (or right-click) the word. Suggestions are at the top of the menu. Click one to replace the word.
- **Jump between mistakes:** press **⌘;** to go to the next misspelled word.
- **Check a whole document:** press **⌘:** (or **Edit → Spelling and Grammar → Show Spelling and Grammar**). You can pick **Tamil** in that window's language menu if another language is chosen.
- **No underlines at all?** In that app, make sure **Edit → Spelling and Grammar → Check Spelling While Typing** is ticked.

You don't need Solmark open for any of this. The checking is done by macOS. Open Solmark only to install, update, remove or change your words.

### 4. Add your own words

When a correct word is underlined, usually a name, a place or a new term, add it on the **My Words** page. Tamil and English words both work. It goes into the dictionary straight away, so no app underlines it again.

macOS's own **Learn Spelling** in the right-click menu works too, but those words stay in macOS's list. Words in **My Words** are part of Solmark's dictionary, kept in one place you can see and edit.

If a common, correctly spelled word is underlined, please [report it](https://github.com/satheez/solmark/issues) so it can go into everyone's dictionary.

### 5. Try it, update it or remove it

- **Try It** has a few sentences with mistakes in them. Click **Check Spelling** to see what macOS finds, and click a suggestion to fix it.
- When a new Solmark version comes with a better dictionary, the Set Up page shows **Update**.
- **Remove…** on the Set Up page takes the Tamil dictionary out again. Your own words are kept for next time.

## Screenshots

| Set Up | My Words | About |
| --- | --- | --- |
| <img src="docs/screenshots/set-up.png" width="280" alt="Set Up page, with Tamil, English (US) and English (UK)"> | <img src="docs/screenshots/my-words.png" width="280" alt="My Words page with five Tamil place names and a name"> | <img src="docs/screenshots/about.png" width="280" alt="About page with the dictionary credits"> |

The screenshots are taken on GitHub's Macs by `.github/workflows/screenshots.yml`, using `scripts/take-screenshots.sh`.

## Troubleshooting

- **English words are underlined in Tamil text.** Tick **English (US)** or **English (UK)** under **Check English too** on the Set Up page, and choose **Tamil** in the Spelling menu (step 2).
- **An app doesn't underline Tamil.** Check **Edit → Spelling and Grammar → Check Spelling While Typing** in that app, then quit and reopen it.
- **Solmark says macOS doesn't list Tamil yet.** Make sure Tamil is ticked under **Spelling → Set Up…** (step 2), click **Restart Spelling**, then **Check Again**. If it still isn't listed, restart your Mac.
- **Still nothing?** Run `./scripts/diagnose-spelling.sh` from the source folder. It only reads, and prints what macOS's spell checker can see. Add its output to an [issue](https://github.com/satheez/solmark/issues).
- **Microsoft Word, Google Docs and some browsers' web apps** use their own spell checker instead of the Mac's, so Solmark can't help there.

## How it works

macOS's spell checker reads Hunspell dictionaries (`.aff` and `.dic` files) from `~/Library/Spelling`, and offers each one as a spelling language in every app once it's ticked under Spelling → Set Up. An Apple engineer [describes this on Apple's developer forums](https://developer.apple.com/forums/thread/694877). Solmark:

1. ships a cleaned-up copy of the open **Thamizha** Tamil dictionary, about 83,600 entries plus affix rules that build their inflected forms;
2. writes it to `~/Library/Spelling/ta.aff` and `ta.dic`, with your own words added, and marks the files as Solmark's so it never overwrites a dictionary it didn't install. It puts a second copy in the spelling service's own folder, `~/Library/Group Containers/group.com.apple.AppleSpell/Library/Spelling`, where recent macOS versions may look;
3. restarts macOS's spelling service (`killall AppleSpell`) so it reads the new files.

To check Tamil and English together, Solmark adds the English words you tick to the same `ta.dic`, as plain words without Tamil affix flags, and adds English letters to the `.aff` file's `TRY` line so English typos get suggestions too. The English lists are SCOWL's Hunspell dictionaries (en_US and en_GB, size 60, MIT and BSD licences) with every inflected form written out by `scripts/prepare-english.py`; they're in `Resources/Dictionaries/en_US` and `en_GB`.

The dictionary is a fixed list plus rules, so it doesn't know every inflected form of every word. If a correct word is underlined, add it to **My Words**, and please [report it](https://github.com/satheez/solmark/issues) so it can go into everyone's dictionary.

### The dictionary

The Tamil word list and rules come from the Thamizha Solthiruthi project, by the Thamizha team, under the Mozilla Public License 1.1. Solmark fixes two broken rule groups in it, adds everyday words it was missing and suggestion rules for common letter mix-ups, and removes a few misspellings that had crept in. [Resources/Dictionaries/ta/README.md](Resources/Dictionaries/ta/README.md) lists every change and how to rebuild it.

To find words worth adding, run any Tamil text through the checker, no Mac needed:

```bash
pip install spylls
python3 scripts/check-words.py some-tamil-text.txt
```

## Privacy

Solmark has no account, no analytics and no update checks, and it makes no network connections. It writes two files to `~/Library/Spelling` and keeps your word list and language choices in `~/Library/Application Support/Solmark`. It never needs an administrator password.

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

Every push is built and tested on GitHub, and changes to the app's screens retake the screenshots. The build also tries macOS's own spell checker with the dictionary, but GitHub's Macs don't run the spelling service the way a signed-in Mac does, so that step is informational only. To check on your own Mac: run `./scripts/build-app.sh --install`, press Install in Solmark, tick Tamil under Spelling → Set Up, then run `swift scripts/system-spellcheck.swift`. Pushing a tag such as `v0.1.0` builds the release and creates a draft with the zip file and checksums.

### Project layout

```
Sources/SolmarkCore          Tamil text, Hunspell word lists, your words, installing (unit-tested)
Sources/Solmark/Engine       app state, bundled dictionary, checking with NSSpellChecker
Sources/Solmark/Views        Set Up, Try It, My Words, About
Resources/Dictionaries/ta    the Tamil dictionary, its licence and Solmark's word lists
Resources/Dictionaries/en_US, en_GB   English word lists added when English is ticked
Tests                        Swift unit tests and dictionary checks
scripts                      build, dictionary, screenshot and diagnosis scripts
docs/screenshots             the screenshots in this README
.github/workflows            build, release and screenshot workflows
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

The app is MIT. See [LICENSE](LICENSE). The Tamil dictionary is under the Mozilla Public License 1.1, and the English word lists come from SCOWL under MIT and BSD licences. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
