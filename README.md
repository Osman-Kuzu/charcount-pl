# charcount-pl
Counts Unicode characters in one or more local UTF-8 text files.
## What it does
Run `perl charcount-pl.pl <file>...` with one or more file paths. It prints one line per file in the form `<file> <chars>`, preserving each path exactly as passed. Raw file bytes are decoded as UTF-8 with core Perl `Encode`, one leading UTF-8 BOM is stripped, CRLF is counted as two characters, and an empty file counts as zero. Invalid UTF-8 or an unreadable file prints an error to stderr and exits 1, while no file arguments print usage to stderr and exit 2. With multiple files, processing stops at the first error after any earlier successful lines have been printed. The tool is local only and does not access the network.
## Quick start
```
perl charcount-pl.pl sample.txt
```
```
sample.txt 14
```
The output says that the local file `sample.txt` contains 14 decoded Unicode characters, including both characters in each CRLF line ending.
## Tests
```
perl test_charcount.pl
```
Core Perl modules only.
## Roadmap
Further work is tracked in [ROADMAP.md](ROADMAP.md), including optional directory recursion.
