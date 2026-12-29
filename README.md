# Dux Modular Shell — Dotfiles v7

Portable MangoWM-first desktop appearance/configuration for Arch Linux with Dux Modular Shell (DMS).

## Install

```bash
git clone https://github.com/Aurora-813/dotfiles-v7.git
cd dotfiles-v7
bash install.sh --dry-run
bash install.sh
```

The installer backs up existing destination files under
`~/.local/state/dotfiles-v7/backups/` before replacing them.

## Scope

- MangoWM configuration and DMS-generated Mango styling
- DMS themes and profiles
- GTK 3 / GTK 4 styling
- Qt5ct / Qt6ct / Kvantum / KDE global appearance files when present
- Cava configuration, shaders and themes
- Ghostty configuration and themes
- Vesktop custom CSS only
- Matugen configuration and templates

Monitor/output layouts and ICC profiles are intentionally excluded because they
are hardware/display-specific. Ratfetch is not bundled: it already works from its
default installation. DMS internal settings, plugin state, account/session data,
cookies, caches, and credentials are not copied.

## Notes

- `manifests/desktop-packages.txt` is a reference list only; no packages are
  installed automatically.
- Review the repository before publishing. In particular, inspect custom CSS,
  Qt settings, and DMS profiles for machine-specific paths.
- `uninstall.sh` restores the most recent backup snapshot. It does not remove
  files that were absent before installation.
