# CLAUDE.md

Guidance for working in this repo.

## What this is

macOS tooling to create `.cbz` comic files (ZIP archives of images) from a single image or a
folder of images. Pure shell + built-in `zip` — no third-party dependencies.

## Layout

- `mkcbz` — the engine. All real logic lives here. A bash script that takes one or more paths and
  makes one `.cbz` per argument, written next to the source.
- `Make CBZ.workflow/` — Finder Quick Action bundle (Automator service). `Contents/document.wflow`
  contains a `__MKCBZ__` placeholder that `install.sh` replaces with the absolute path to `mkcbz`.
- `install.sh` — symlinks `mkcbz` onto `PATH` and installs the Quick Action to `~/Library/Services/`.
  `./install.sh --uninstall` reverses both.
- `README.md` — user-facing docs.

## Behavior contract (keep these invariants)

- **One `.cbz` per argument.** Multiple images → one archive each. Multiple folders → one archive
  each (bundling that folder's images). This per-argument loop is the core UX — don't change it to
  merge inputs.
- Output is written **next to the source**, named after it (`Folder/` → `Folder.cbz`, `img.png` →
  `img.cbz`).
- **Never overwrite:** clashing names get a ` 2`, ` 3`, … suffix via `unique_target()`.
- Folders include **top-level images only** (`find -maxdepth 1`), in **natural order**
  (`sort -zV`), skipping hidden files / `.DS_Store`.
- Recognized extensions (case-insensitive) are listed in `IMAGE_EXTS` in `mkcbz`. Add new formats
  there only.
- Archives use `zip -j -X -0` (flat, no metadata, stored/no recompression). Keep store mode — images
  are already compressed and recompressing risks quality loss.

## Conventions

- Filenames with spaces and special chars must stay safe: use `-print0` / `-d ''` and quoted
  expansions throughout. Don't introduce word-splitting on paths.
- Keep it dependency-free (only system `zip`, `find`, `sort`).

## Testing changes to `mkcbz`

No test suite. Verify manually against a temp folder of numbered pages plus a `.DS_Store` and a
non-image, and a single loose image. Check: page order is natural, junk excluded, overwrite suffixing
works, and exit code is non-zero on failure. After touching the Quick Action, re-run `./install.sh`
and `plutil -lint` the installed `document.wflow`.
