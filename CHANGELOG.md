# Changelog

All notable changes to Simple Scrolling Loot will be documented in this file.

## [Unreleased]

## [0.10.1] - 2026-12-14

- **Item Prices** explains where to enable Auctionator's Autoscan when available
  and how to start a manual Full Scan.
- Lua 5.1 and package checks passed for the existing Era, TBC Anniversary,
  and Forever TOCs. In-game verification of the help text remains pending.

## [0.10.0] - 2026-12-14

### Added

- **Item Prices** lets each quality independently show no price, vendor price,
  Auctionator AH price, or AH price with vendor fallback. The update carries
  over existing price preferences. AH prices show the estimate for the looted stack.
- The **Item Prices** tab explains how Auctionator supplies prices and where to
  run an optional Full Scan.

### Fixed

- Item preview uses a fixed set of four tradable items from Common through Epic.
  Price settings affect the displayed amounts.

### Testing

- Lua 5.1 tests cover independent price sources, migration of older settings,
  stack pricing, missing Auctionator data, and preview order. All three TOCs
  passed validation.
- The pricing changes were deployed to Classic Era `1.15.9.70576`
  (Interface `11509`) and WoW Forever `1.60.1.71346` (Interface `16001`).
  TBC Anniversary `2.5.6` targets Interface `20506`. Full in-game testing of
  the final pricing controls, loot scenarios, and additional locales is pending.

## [0.9.0] - 2026-12-04

### Added

- **Appearance > Text effect** adds shadow and two outline strengths for loot
  notification text, along with options for no effect and the Blizzard default.
- **Text effect strength** lets you adjust the shadow or outline from 1 to 5.

### Testing

- Lua 5.1 checks passed for effect selection, strength, font fallback, saved
  settings, and all three TOCs. The feature was deployed to Classic Era
  `1.15.9.70576` (Interface `11509`) and WoW Forever `1.60.1.71139`
  (Interface `16001`). TBC Anniversary uses Interface `20506`.
- Visual verification of the full strength range, live loot and locale testing,
  and a live TBC Anniversary pass remain pending. The installed Era and Forever
  build numbers above identify the deployment targets.

## [0.8.0] - 2026-11-10

### Added

- Optional startup chat hint: turn off **Show login message** at the bottom of
  General settings. The preference persists across logins and UI reloads.

### Testing

- Lua 5.1, saved preference persistence, default/upgrade behavior, and TOC checks passed.
- Deployed to installed Classic Era and Forever clients. Manual in-game checkbox,
  layout, login, and reload checks remain pending; no new live build or locale
  validation is claimed. Existing interface metadata is unchanged.

## [0.7.0] - 2026-09-19

### Added

- Built-in Arial Narrow, Friz Quadrata TT, Morpheus, and Skurri choices, available
  without a shared-font provider. These use existing WoW font assets.
- Appearance font selector using fonts registered by enabled addons through
  LibSharedMedia-3.0. Integration is optional; no library or font files are bundled.
- Immediate updates to visible notifications, support for late-loading font
  providers, and a Blizzard fallback that preserves an unavailable selection.

### Testing

- Offline Lua 5.1, font selection/fallback, late-provider, database migration,
  notification rendering, and all three client TOC checks passed.
- Manual font checks pending on Era, TBC, and Forever: change fonts with preview
  visible, reload, disable/re-enable the provider, and try a long item name.
- Capture `/ssloot debug api` with each live-client test.

## [0.6.1] - 2026-09-19

### Changed

- Move width, travel distance, fade-out time, and spacing to Advanced.
- Place preview and move actions side by side and grey out notification settings
  when the addon is disabled, preserving access to its master switch and diagnostics.

### Fixed

- Fit navigation tabs inside the Blizzard Settings panel and scroll long pages
  so controls do not collide with the footer.
- Remove overlapping inline descriptions; keep help in control tooltips and
  shorten everyday setting labels.

### Testing

- Offline Lua 5.1, behavior, and three-client TOC checks passed.
- Manual check pending in live clients: open SSL through Blizzard Settings and
  `/ssl`, visit all tabs, scroll to the last control, and check quality selection,
  bags/bank counts, tooltips, preview, and moving/saving the position.

## [0.6.0] - 2026-09-18

### Changed

- Promote WoW Forever support from beta to a stable multi-client release.
- Publish the CurseForge file as a full release for Classic Era, TBC
  Anniversary, and WoW Forever.

### Testing

- Offline Lua 5.1, parser, behavior, and three-client TOC checks passed.
- Live WoW Forever operation was confirmed by the user after testing the beta
  build. The exact diagnostic report and complete loot-scenario matrix were not
  captured.

## [0.6.0-beta.1] - 2026-09-17

### Added

- Add a dedicated `Camelot` TOC for the WoW Forever beta (`1.60.1`,
  Interface `16001`).
- Report WoW Forever as its own supported client family in `/ssloot debug api`.

### Changed

- Publish one CurseForge beta file for Classic Era, TBC Anniversary, and WoW
  Forever while upstream packager flavor detection catches up with Camelot.

### Testing

- Offline Lua 5.1, parser, behavior, and three-client TOC checks passed.
- WoW Forever startup, loot events, settings, rendering, and taint behavior
  require validation in the live beta client.

## [0.5.1] - 2026-08-11

### Fixed

- Use a dedicated 256px TGA icon in the in-game AddOns list.

### Changed

- Replace the addon-specific Windows deployer with one shared launcher that
  validates and updates Simple Scrolling Loot, Better Loot Rolls, and Simple
  Arsenal Swap in a single run.
- Close the Windows deployment window automatically on success and keep it open
  when an error needs to be read.

## [0.5.0] - 2026-07-29

### Added
- Add a standalone **Test Notifications** button beside **Save** while choosing
  the notification position without the settings window.

## [0.4.0] - 2026-07-29

### Added
- Show a short settings and preview hint after every login on a supported
  client.

### Changed
- Place **Preview Notifications** on a separate footer row above the
  bottom-right close action so the controls cannot overlap in narrower panels.
- Close the settings window while moving notification position, show a
  standalone **Save** button, and reopen settings after saving.
- Redesign the options window into focused General, Appearance, Movement &
  Position, and Advanced pages.
- Replace technical labels such as `Anchor`, numeric item-quality values, and
  row opacity with plain-language controls, visible explanations, named rarity
  choices, and a guided Move Notifications workflow.
- Keep preview and position controls available from every options page, and
  disable settings that have no effect in the current configuration.

## [0.3.6] - 2026-07-27

### Fixed
- Display `PLAYER_MONEY` gains immediately while the player is actively
  looting, including a short grace period for auto-loot event ordering, instead
  of waiting for a later `CHAT_MSG_MONEY` event.
- Preserve chat correlation outside loot so unrelated gains such as selling,
  mail, or trades are not mislabeled as looted money.

## [0.3.5] - 2026-07-27

### Fixed
- Keep the newest notification above older rows while they move away from the
  anchor, preventing smooth reflow from looking like delayed loot display.
- Shorten row reflow to 120 ms so rapid bursts remain smooth and responsive.

## [0.3.4] - 2026-07-27

### Fixed
- Smooth row reflow during rapid item and money loot bursts instead of jumping
  active notifications by a full row at a time.
- Prevent content refreshes and pooled-row setup from briefly flashing
  notifications at full opacity or before their first position is assigned.

## [0.3.3] - 2026-07-26

### Changed
- Remove the redundant large money-row icon; denomination icons remain beside
  each gold, silver, and copper value.

## [0.3.2] - 2026-07-26

### Fixed
- Match the money-notification row icon to the highest denomination received
  instead of always showing gold coins.

## [0.3.1] - 2026-07-26

### Changed
- Replace the combined owned-item total with separate non-zero `Bags` and
  `Bank` counts.
- Refresh active item counts after the client's delayed bag update so the
  looted quantity is included.

## [0.3.0] - 2026-07-26

### Added
- Add an opt-in notification total for copies of the looted item held in bags
  and bank.

## [0.2.0] - 2026-07-26

### Fixed
- Recover safely from corrupt SavedVariables and validate nested, enum, and
  cross-field settings.
- Parse Blizzard loot formats with positional arguments used by reordered
  localizations.
- De-duplicate uncached item requests and reliably expire unresolved records.
- Correlate wallet deltas with money-loot messages without dropping separate
  rapid gains.
- Apply downward travel to animation, make item interaction reachable, bound
  long rows, and prevent stale frame anchors.
- Stop the animation driver while idle and unregister notification events while
  the addon is disabled.

### Added
- Explicit WoW Classic Era, Hardcore, and Burning Crusade Classic client-family
  detection.
- Separate Vanilla (`11509`) and TBC (`20506`) TOC metadata.
- Expanded API report with client family, loaded modules, registered events,
  critical capabilities, and debug event arguments.
- Configurable row opacity, maximum width, mouse interaction, and position
  reset.
- Lua 5.1 regression tests and mandatory CI validation before packaging.

### Changed
- Remove the unverified, English-only honor notification experiment from the
  current release scope.
- Publish packages only from version tags.

## [0.1.0] - 2026-07-25

### Fixed
- Ignore party and raid member loot messages; notifications now accept only
  verified Blizzard self-loot formats.
- Add spacing between Debug Logging and the Scroll Direction dropdown.
- Resolve preview-item icons from the active client instead of relying on
  hard-coded texture paths.

### Changed
- Publish Alpha development builds to CurseForge for every push to `main`.
- Add complete installation, configuration, support, and CurseForge project
  descriptions.
- Replace ineffective background colour and style controls with a working
  Rounded Corners option and immediate preview updates.
- Update default notification settings to the tested configuration.
- Remove every Blizzard loot-window manipulation feature and setting.

## [0.1.0-alpha.2] - 2026-07-25

### Added
- Initial project structure for Simple Scrolling Loot.
- WoW Classic Era API compatibility probe (`/ssloot debug api`).
- Standalone notification rendering engine with frame pooling.
- Configurable notification anchor with unlock and drag mode.
- Item loot parser with localized format string matching and quality coloring.
- Money gain tracking with coin icon formatting and duplicate suppression.
- Optional vendor value calculation.
- Modern & Classic Options UI integration.
- Optional Blizzard Loot Frame hiding controller with safe fail-open rules.
- SavedVariables persistence (`SimpleScrollingLootDB`).
- Slash command handler (`/simplescrollingloot`, `/ssloot`).
