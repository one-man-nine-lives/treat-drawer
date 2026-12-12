# Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project uses [Semantic Versioning](https://semver.org/).

Issue links lead to the original project, [Stupid Simple Launcher](https://github.com/heqro/stupid-simple-launcher).

## [2.0.0] - 2026-12-13

Forked from Stupid Simple Launcher 1.9.4, renamed to Treat Drawer, and ported to Plasma 6 and Qt 6 ([#44]).

### Added

- Choose how many rows of applications to show. The sidebar shows twice as many categories, both lists line up, and icons are sized to fit
- Adjustable space between columns
- Collapse the categories sidebar to its icons (the default); hover an icon to see its name
- Write your own search bar text, or trim the standard one
- Search also finds recent documents, places and bookmarks
- Its own icon
- Start the menu on Recent Files or Recent Applications ([#27])
- Change category with Ctrl+Up and Ctrl+Down ([#24])
- Change page with the mouse wheel ([#30])
- Hold an application to open its menu on touchscreens ([#37])
- Optional close button ([#34])
- Adjustable size for the session buttons ([#39])
- Drag to reorder inside the Favorites category
- Translation template ([#43])

### Changed

- The first opening is about twice as fast, because icons are loaded in the background after login
- The mouse wheel scrolls whole rows, so none is ever cut
- The rows setting replaces the separate sizes for applications and categories
- Category icons are centered when names are hidden ([#33])
- The sidebar is slightly wider by default when expanded, so fewer names are cut off

### Removed

- The "Samples" blur setting, because Qt 6's blur has no such option

### Fixed

- Page mode took seconds to open the first time; pages are now filled as you get to them
- The search bar text disappeared when the search bar had the focus
- The panel button was tiny on vertical panels and capped at 48 px on thick ones
- The sidebar highlights the category that is actually shown, including when starting on Favorites ([#35])
- The grid keeps the right category after the screen is rotated or the icons are resized ([#36])
- The Lock button uses KDE's own translation ([#6])
- The "Show Recent Files" and "Show Recent Applications" settings were swapped
- The Material search bar had a black border until it was first used

[2.0.0]: https://github.com/one-man-nine-lives/treat-drawer/releases/tag/v2.0.0
[#6]: https://github.com/Goldaracena/stupid-simple-launcher/issues/6
[#24]: https://github.com/Goldaracena/stupid-simple-launcher/issues/24
[#27]: https://github.com/Goldaracena/stupid-simple-launcher/issues/27
[#30]: https://github.com/Goldaracena/stupid-simple-launcher/issues/30
[#33]: https://github.com/Goldaracena/stupid-simple-launcher/issues/33
[#34]: https://github.com/Goldaracena/stupid-simple-launcher/issues/34
[#35]: https://github.com/Goldaracena/stupid-simple-launcher/issues/35
[#36]: https://github.com/Goldaracena/stupid-simple-launcher/issues/36
[#37]: https://github.com/Goldaracena/stupid-simple-launcher/issues/37
[#39]: https://github.com/Goldaracena/stupid-simple-launcher/issues/39
[#43]: https://github.com/Goldaracena/stupid-simple-launcher/issues/43
[#44]: https://github.com/Goldaracena/stupid-simple-launcher/issues/44
