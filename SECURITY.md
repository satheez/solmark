# Security

## Reporting a problem

Please **don't** open a public issue for a security problem. Instead, use GitHub's private reporting: go to the [Security tab](https://github.com/satheez/solmark/security) and choose **Report a vulnerability**.

Include what you found, how to reproduce it, and which version of Solmark and macOS you used.

## What Solmark does and doesn't do

- It makes no network connections: no accounts, analytics or update checks.
- It writes only two files into `~/Library/Spelling` (`ta.aff` and `ta.dic`), and its own files into `~/Library/Application Support/Solmark`.
- It never overwrites or deletes a dictionary it didn't install. Another Tamil dictionary is moved to `~/Library/Application Support/Solmark/Backup` first, and put back when you remove Solmark's.
- The only other thing it runs is `killall AppleSpell`, which restarts macOS's spelling service so it reads the new files. macOS starts it again by itself.
- It never asks for your password.

## Supported versions

Security fixes go into the latest release.
