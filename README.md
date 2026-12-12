<p align="center">
  <img src="previews/logo.png" width="128" alt="A white cat peeking out of an open drawer">
</p>

<h1 align="center">Treat Drawer</h1>

A fullscreen launcher with your applications, search, favorites, categories and session buttons.

Treat Drawer is a Plasma 6 fork of [Stupid Simple Launcher](https://github.com/heqro/stupid-simple-launcher) 1.9.4 by Héctor Iglesias (heqro), who designed and wrote the original for Plasma 5. It also fixes many of the issues reported there, and is maintained separately from the original.

It is part of [One Man Nine Lives](https://github.com/one-man-nine-lives/one-man-nine-lives), a Plasma 6 suite where every name is half human, half cat: the drawer that has everything in it, and the one that gets a cat running.

![All applications](previews/all-applications.png)
![Pages, favorites and the Material search bar](previews/pages.png)

## Install

Get it from the [KDE Store](https://store.kde.org/p/2384121): in *Add or Manage Widgets*, choose *Get New Widgets* → *Download New Plasma Widgets* and search for "Treat Drawer".

Or download the `.plasmoid` file from the [latest release](https://github.com/one-man-nine-lives/treat-drawer/releases/latest), then:

    kpackagetool6 -t Plasma/Applet -i treat-drawer-*.plasmoid

Add it to a panel with *Add or Manage Widgets*. To replace your current launcher, right-click that launcher and choose *Show Alternatives*.

It needs Plasma 6 and was tested on Plasma 6.7, on both X11 and Wayland.

## Keys

| Key | Action |
| --- | --- |
| Type anything | Search |
| Enter | Open the selected result |
| Arrows | Move through the grid |
| Ctrl+Down / Ctrl+Up | Next / previous category |
| Esc | Clear the search, then close |

## Translating

Copy `translate/template.pot` to `translate/<language>.po`, translate it, and run `./package.sh`.

See [CHANGELOG.md](CHANGELOG.md) for what changed since 1.9.4.

## License

GPL-2.0-or-later, like the original. Parts come from KDE's Kicker by Eike Hein and from Redshift Control by Martin Kotelnik.

The icon is © 2026 techonerd, CC BY-SA 4.0, and is drawn by `tools/icon.py`.

Made with love and purr
