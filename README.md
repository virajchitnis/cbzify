# cbzify

Quickly turn a **single image** or a **folder of images** into a `.cbz` comic file on macOS.
A `.cbz` is simply a ZIP archive of images — these tools just make creating one a one-click / one-command job.

## What you get

- **`mkcbz`** — the engine. A small bash script (no dependencies beyond the built-in `zip`).
- **Terminal command** — `mkcbz <file-or-folder>` (supports multiple arguments).
- **Finder Quick Action** — right-click an image or folder → **Quick Actions → Make CBZ**.

The `.cbz` is always written **next to the source**, named after it:
- Folder `My Comic/` → `My Comic.cbz` in the same parent directory.
- Image `cover.png` → `cover.cbz` beside it.

## Install

```sh
./install.sh
```

This symlinks `mkcbz` into a directory on your `PATH` (`/usr/local/bin`, `/opt/homebrew/bin`,
or `~/.local/bin`) and installs the Quick Action into `~/Library/Services/`.

If the installer reports that its chosen bin directory isn't on your `PATH`, add the printed line to
`~/.zshrc` and open a new terminal.

If **Make CBZ** doesn't show up in Finder right away, enable it under
**System Settings → Keyboard → Keyboard Shortcuts → Services → Files and Folders**.

## Usage

Terminal:

```sh
mkcbz ~/Comics/Issue-01           # folder -> Issue-01.cbz
mkcbz cover.png                   # single image -> cover.cbz
mkcbz chapter1 chapter2 chapter3  # batch
```

Finder: select one or more images, or a folder → right-click → **Quick Actions → Make CBZ**.

## Behavior details

- Bundles these image types (case-insensitive): `jpg jpeg png gif webp bmp tif tiff avif heic`.
- For a folder, only **top-level** images are included, in **natural page order**
  (`page1, page2 … page10`, not `page1, page10, page2`).
- Hidden files (e.g. `.DS_Store`) and non-images are skipped.
- Images are **stored, not recompressed** — fast, and avoids quality loss.
- Never overwrites: if `Name.cbz` exists, it writes `Name 2.cbz`, `Name 3.cbz`, …

## Uninstall

```sh
./install.sh --uninstall
```

Removes the `mkcbz` symlink and the Quick Action.
