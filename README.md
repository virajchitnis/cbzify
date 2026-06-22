# cbzify

Quickly turn a **single image** or a **folder of images** into a `.cbz` comic file on macOS —
and extract one back into a folder of images. A `.cbz` is simply a ZIP archive of images; these
tools just make packing and unpacking one a one-click / one-command job.

## What you get

Two small bash scripts (no dependencies beyond the built-in `zip`/`unzip`), each available both as a
terminal command and as a Finder right-click Quick Action:

- **`mkcbz`** — make a `.cbz`. Right-click an image or folder → **Quick Actions → Make CBZ**.
- **`uncbz`** — extract a `.cbz`. Right-click a `.cbz` → **Quick Actions → Extract CBZ**.

Output is always written **next to the source**, named after it:
- `mkcbz`: folder `My Comic/` → `My Comic.cbz`; image `cover.png` → `cover.cbz`.
- `uncbz`: `My Comic.cbz` → a `My Comic/` folder of images.

## Install

```sh
./install.sh
```

This symlinks `mkcbz` and `uncbz` into a directory on your `PATH` (`/usr/local/bin`,
`/opt/homebrew/bin`, or `~/.local/bin`) and installs both Quick Actions into `~/Library/Services/`.

If the installer reports that its chosen bin directory isn't on your `PATH`, add the printed line to
`~/.zshrc` and open a new terminal.

If a Quick Action doesn't show up in Finder right away, enable it under
**System Settings → Keyboard → Keyboard Shortcuts → Services → Files and Folders**.

## Usage

```sh
# Make
mkcbz ~/Comics/Issue-01           # folder -> Issue-01.cbz
mkcbz cover.png                   # single image -> cover.cbz
mkcbz chapter1 chapter2 chapter3  # batch -> one .cbz each

# Extract
uncbz ~/Comics/Issue-01.cbz       # -> Issue-01/ folder of pages
uncbz *.cbz                       # batch -> one folder each
```

Finder: select one or more images/folders → **Quick Actions → Make CBZ**; or select one or more
`.cbz` files → **Quick Actions → Extract CBZ**.

## Behavior details

- One archive (or one extracted folder) **per selected item** — inputs are never merged.
- `mkcbz` bundles these image types (case-insensitive): `jpg jpeg png gif webp bmp tif tiff avif heic`.
- For a folder, only **top-level** images are included, in **natural page order**
  (`page1, page2 … page10`, not `page1, page10, page2`).
- Hidden files (e.g. `.DS_Store`) and non-images are skipped.
- Images are **stored, not recompressed** — fast, and avoids quality loss.
- `uncbz` flattens the archive into a plain folder of pages (accepts `.cbz` and `.zip`).
- Never overwrites: a clashing `Name.cbz` / `Name/` gets a ` 2`, ` 3`, … suffix.

## Uninstall

```sh
./install.sh --uninstall
```

Removes both command symlinks and both Quick Actions.
