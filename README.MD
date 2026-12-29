# bartopOS 2.1

A clean, modern theme for [Pegasus Frontend](https://pegasus-frontend.org/), designed specifically for arcade cabinets and bartop machines, with controller-first navigation and a particular focus on 1280 × 1024 displays.

Based on gameOS v1.12 by Seth Powell, bartopOS combines a redesigned interface with extensive customization while retaining the original project's spirit.

## What's new in 2.1

- **New Wheel view** — Browse up to 13 game logos along a mirrored elliptical arc, with progressively smaller and dimmer neighboring logos. Choose the wheel position, size and either Oval glow or Logo glow. Both highlights follow the selected theme. Confirm a game to launch it directly.
- **Dynamic Wheel media** — A fitted, centered media area above a fixed title and metadata. Screenshots and video cycle with gentle fades; a game logo is used if no other media is available. The description scrolls if necessary. Media, description, video audio, background and scanlines can be customized independently.
- **Redesigned Home settings** — Enable or disable each of five collection slots directly, choose its type, game count (1–50) and thumbnail format (Wide, Tall, Square or Box Art), and preview all enabled collections in a single modal window. Each slot retains its preferences.
- **Independent Home and Grid controls** — Separate video thumbnail, audio, logo and title visibility settings, with consistent thumbnail format icons. Compatible saved video preferences are inherited until independently changed.
- **Expanded List view** — Compact, Normal or Large density, Left/Center/Right title alignment, and adjustable widths from 20% to Full. Full-width List hides the details panel and launches directly. In split List, confirming a title moves focus to the Play game button.
- **Continuous mouse navigation** — Leave the pointer near the upper or lower content edge in Home, Grid, List or Wheel to scroll automatically. Speed increases toward the edge and adapts to the measured controller repeat rate. Scroll stops at the collection limits, when leaving the zone, or when switching input or context.
- **Consistent favorites and focus** — Proportional focus-colored favorite badges on Home and Grid thumbnails; accent-colored favorite hearts beside titles in List, Wheel and Game Details. Active Home collection titles remain fully visible in the focus color. Porcelain uses intense coral red for the focus.
- **Contextual Help Buttons** — The instructions track the current focus and actual action, including Launch, Select, Toggle favorite and Back. The Home icon shows only Settings and Menu when Home is already open.
- **More reliable Box Art** — Stable platform-specific grid geometry based on representative artwork, preserving each cover's original proportions and preventing stale row spacing when changing thumbnail formats.
- **Shared media styling and background rendering** — Theme-colored media borders, consistent scanlines in Wheel, List and Game Details, and softly feathered Wheel backgrounds.
- **Safer upgrades** — Centralized validation of saved settings, compatible values and legacy migrations retained, and unsupported values replaced by valid defaults. New preferences receive defaults or inherit their corresponding legacy setting.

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

The gallery below shows the existing bartopOS 2.0 interface. Some settings and visual details have changed in 2.1; the new Wheel view is not yet pictured.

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

1. Download `bartopOS-2.1.zip` from the [bartopOS releases page](https://github.com/fastpop72/bartop/releases).
2. Extract the theme into your [Pegasus themes directory](https://pegasus-frontend.org/docs/user-guide/installing-themes/) in a folder named `bartopOS`.
3. Select bartopOS in the Pegasus theme settings.

When upgrading from an earlier version, back up your existing theme and replace its folder with the new complete version to avoid retaining obsolete files. Keep the folder named `bartopOS`; the theme reads saved compatible Pegasus preferences and validates outdated values.

## Compatibility

This theme targets Pegasus builds using Qt 5. Video playback depends on the multimedia backend and available codecs. Windows users experiencing playback problems may need to configure a suitable DirectShow decoder, such as LAV Video Decoder (available through the [K-Lite Codec Pack](https://www.codecguide.com/download_kl.htm)).

The final 2.1 candidate (Beta 14 with Update 8) was approved by the maintainer after testing on a Windows bartop. The release also passes 111 automated JavaScript test groups and static checks of all 53 QML components. These checks do not replace runtime or multimedia testing on other platforms; compatibility may vary.

## Game artwork and metadata

[Skraper](https://www.skraper.net/) can be used to acquire the following recommended media:

- Screenshots
- Videos
- Fanart
- Box art
- Game logos (wheel artwork)

If media is missing, check the corresponding metadata and enable the appropriate additional data source in Pegasus. EmulationStation game lists may be converted using the [Pegasus metadata conversion tool](https://pegasus-frontend.org/tools/convert/).

## Documentation

The changelog, audit and testing guide record the final 2.1 release and retain the development history of 2.0 and 2.1. The release entries supersede earlier beta notes.

- [Changelog](CHANGELOG.md)
- [Technical audit (Italian)](AUDIT.md)
- [Testing guide (Italian)](TESTING.md)

## Support my work

If you enjoy bartopOS, consider supporting its development. Every contribution is appreciated and helps me keep this project free and open source.

[![Support me on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/r3tro80)

## Credits and license

bartopOS is maintained by fastpop72 and is based on gameOS v1.12 by Seth Powell.

Distributed under the GNU General Public License, version 3 or later. See [LICENSE](LICENSE) for details.
