# bartopOS 2.0

A clean, modern theme for [Pegasus Frontend](https://pegasus-frontend.org/), designed specifically for arcade cabinets and bartop machines, with controller-first navigation and a particular focus on 1280 × 1024 displays.

Based on gameOS v1.12 by Seth Powell, bartopOS 2.0 brings a redesigned interface and expanded customization while retaining the original project's spirit.

## What's new in 2.0

- **Redesigned interface** — Rounded thumbnails, breathing focus outlines, title capsules, smooth transitions and contextual scrolling gradients.
- **Seven color themes** — Blue, Porcelain (light), Amber, Outrun, Miami, Inferno and Electric.
- **Persistent platform bar** — Dedicated Home and Settings icons, adaptive platform tiles and clear visual feedback for the active system.
- **Redesigned List View** — A split layout with adjustable list width and density, artwork, game details, favorites, media and direct game launch.
- **Enhanced Grid View** — Wide, Tall, Square and Box Art thumbnail formats, improved artwork proportions, configurable columns and title visibility.
- **Customizable Home Page** — Five configurable collections, independent thumbnail layouts and optional game titles.
- **Redesigned Game Details** — Four presentation modes, customizable screenshot, fanart or video backgrounds, optional scanlines and related games.
- **Unified media gallery** — Screenshot-first browsing, proportional image and video display, thumbnail navigation and mouse-activated scrolling, without a media counter.
- **Reorganized Settings** — Sidebar or Tabs layouts, contextual options and independent preferences for Home, Grid, List and Game Details. Blue, Grid and Sidebar are the initial defaults; existing saved preferences are preserved.
- **Flexible game launching** — Choose whether to open game details or launch directly from Home or Grid, with an optional loading-screen transition.
- **Arcade-first navigation** — Keyboard, joystick and gamepad controls using Pegasus mappings, alphabetic navigation (Go to), favorites, sorting, empty-state messages and contextual help. Optional mouse and trackball support is enabled by default, with five cursor styles and draggable, hover-activated scrollbars. Keyboard and controller navigation remain available alongside the pointer.
- **Under-the-hood improvements** — Refactored QML architecture, shared components, redesigned video playback lifecycle, diagnostic logging and improved game selection restoration.

## Screenshots

<p align="center">
  <a href="assets/images/screenshots/01-home-blue.webp"><img src="assets/images/screenshots/01-home-blue.webp" alt="Home — Blue" width="49%"></a>
  <a href="assets/images/screenshots/02-grid-blue.webp"><img src="assets/images/screenshots/02-grid-blue.webp" alt="Grid View — Blue" width="49%"></a>
</p>

<p align="center">
  <a href="assets/images/screenshots/03-grid-porcelain.webp"><img src="assets/images/screenshots/03-grid-porcelain.webp" alt="Grid View — Porcelain" width="49%"></a>
  <a href="assets/images/screenshots/04-list-blue.webp"><img src="assets/images/screenshots/04-list-blue.webp" alt="List View — Blue" width="49%"></a>
</p>

<p align="center">
  <a href="assets/images/screenshots/05-game-details.webp"><img src="assets/images/screenshots/05-game-details.webp" alt="Game Details" width="49%"></a>
  <a href="assets/images/screenshots/06-media-gallery.webp"><img src="assets/images/screenshots/06-media-gallery.webp" alt="Media gallery" width="49%"></a>
</p>

<p align="center">
  <a href="assets/images/screenshots/07-settings-general.webp"><img src="assets/images/screenshots/07-settings-general.webp" alt="General settings" width="49%"></a>
  <a href="assets/images/screenshots/08-settings-list.webp"><img src="assets/images/screenshots/08-settings-list.webp" alt="List settings" width="49%"></a>
</p>

<p align="center">
  <a href="assets/images/screenshots/09-settings-grid.webp"><img src="assets/images/screenshots/09-settings-grid.webp" alt="Grid settings" width="49%"></a>
  <a href="assets/images/screenshots/10-go-to-letter.webp"><img src="assets/images/screenshots/10-go-to-letter.webp" alt="Go to letter" width="49%"></a>
</p>

## Installation

1. Download the theme from the [bartopOS GitHub repository](https://github.com/r3tro80/bartopOS).
2. Extract the theme into your [Pegasus themes directory](https://pegasus-frontend.org/docs/user-guide/installing-themes/) in a folder named `bartopOS`.
3. Select bartopOS in the Pegasus theme settings.

When upgrading from an earlier version, back up your existing theme and replace its folder with the new complete version to avoid retaining obsolete files.

## Compatibility

This theme targets Pegasus builds using Qt 5. Video playback depends on the multimedia backend and available codecs. Windows users experiencing playback problems may need to configure a suitable DirectShow decoder, such as LAV Video Decoder (available through the [K-Lite Codec Pack](https://www.codecguide.com/download_kl.htm)).

The latest changes have been checked with automated JavaScript tests and static QML checks. The final beta and all subsequent fixes, including platform logos in Blue and Porcelain, were confirmed working by the maintainer on a Windows bartop. Compatibility on other platforms and multimedia backends may vary.

## Game artwork and metadata

[Skraper](https://www.skraper.net/) can be used to acquire the following recommended media:

- Screenshots
- Videos
- Fanart
- Box art
- Game logos (wheel artwork)

If media is missing, check the corresponding metadata and enable the appropriate additional data source in Pegasus. EmulationStation game lists may be converted using the [Pegasus metadata conversion tool](https://pegasus-frontend.org/tools/convert/).

## Documentation

The changelog, audit and testing guide retain the development history of 2.0; later fixes supersede earlier beta notes.

- [Changelog](CHANGELOG.md)
- [Technical audit (Italian)](AUDIT.md)
- [Testing guide (Italian)](TESTING.md)

## Credits and license

bartopOS is maintained by r3tro80 and is based on gameOS v1.12 by Seth Powell.

Distributed under the GNU General Public License, version 3 or later. See [LICENSE](LICENSE) for details.
