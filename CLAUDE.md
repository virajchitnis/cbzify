# CLAUDE.md

Guidance for working in this repo.

## What this is

macOS tooling to create `.cbz` comic files (ZIP archives of images) from a single image or a
folder of images, and to extract a `.cbz` back into a folder of images. Pure shell + built-in
`zip`/`unzip` — no third-party dependencies.

## Layout

- `mkcbz` — the make engine. Takes one or more paths and makes one `.cbz` per argument, next to the
  source.
- `uncbz` — the extract engine. Takes one or more `.cbz`/`.zip` files and unpacks each into a folder
  named after it, next to the source. Mirrors `mkcbz` (per-argument loop, never-overwrite suffixing).
- `Make CBZ.workflow/` and `Extract CBZ.workflow/` — Finder Quick Action bundles (Automator
  services). Each `Contents/document.wflow` contains a placeholder (`__MKCBZ__` / `__UNCBZ__`) that
  `install.sh` replaces with the absolute path to the matching script.
- `install.sh` — for each tool, symlinks the command onto `PATH` and installs its Quick Action to
  `~/Library/Services/`. The tool list lives in the `TOOLS` array; add a tool there to wire it up.
  `./install.sh --uninstall` reverses everything.
- `README.md` — user-facing docs.

## Behavior contract (keep these invariants)

- **One output per argument.** `mkcbz`: multiple images → one archive each; multiple folders → one
  archive each. `uncbz`: multiple `.cbz` → one folder each. This per-argument loop is the core UX —
  don't change it to merge inputs.
- Output is written **next to the source**, named after it (`mkcbz`: `Folder/` → `Folder.cbz`,
  `img.png` → `img.cbz`; `uncbz`: `Comic.cbz` → `Comic/`).
- **Never overwrite:** clashing names get a ` 2`, ` 3`, … suffix (`unique_target()` in `mkcbz`,
  `unique_dir()` in `uncbz`).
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

## Testing changes

No test suite. Verify manually against a temp folder of numbered pages plus a `.DS_Store` and a
non-image, and a single loose image. Check: page order is natural, junk excluded, overwrite suffixing
works, and exit code is non-zero on failure. The quickest end-to-end check is a round trip —
`mkcbz` a folder, then `uncbz` the result and confirm the pages come back. After touching a Quick
Action, re-run `./install.sh` and `plutil -lint` the installed `document.wflow`.
