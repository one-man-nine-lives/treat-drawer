# Changelog

Issue numbers refer to the [original project](https://github.com/heqro/stupid-simple-launcher/issues).

## 2.0.0

Forked from Stupid Simple Launcher 1.9.4, renamed to Treat Drawer, and ported to Plasma 6 and Qt 6 (#44).

### Fixed
- The sidebar highlights the category that is actually shown, including when starting on Favorites (#35)
- The grid keeps the right category after the screen is rotated or the icons are resized (#36)
- The Lock button uses KDE's own translation (#6)
- The "Show Recent Files" and "Show Recent Applications" settings were swapped
- The Material search bar had a black border until it was first used

### Added
- Its own icon
- Start the menu on Recent Files or Recent Applications (#27)
- Change category with Ctrl+Up and Ctrl+Down (#24)
- Change page with the mouse wheel (#30)
- Hold an application to open its menu on touchscreens (#37)
- Optional close button (#34)
- Adjustable size for the session buttons (#39)
- Drag to reorder inside the Favorites category
- Translation template (#43)

### Changed
- Category icons are centered when names are hidden (#33)
- The sidebar is slightly wider by default, so fewer names are cut off
- The "Samples" blur setting is gone, because Qt 6's blur has no such option
