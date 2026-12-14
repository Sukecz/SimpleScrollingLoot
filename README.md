# Simple Scrolling Loot

In **Appearance > Font**, choose Arial Narrow, Friz Quadrata TT, Morpheus, or
Skurri directly from WoW, alongside the Blizzard default. Other enabled addons
can add more choices through LibSharedMedia-3.0.
Selections apply immediately to notifications and previews. If a provider is
disabled, SSL temporarily uses the default while retaining your saved choice.
SSL does not bundle external libraries or font files.

<p align="center">
  <img src="assets/ssl.png" alt="Simple Scrolling Loot logo" width="280">
</p>

**Simple Scrolling Loot** (`SimpleScrollingLoot`) is a lightweight,
zero-dependency loot notification addon for World of Warcraft. It
renders its own notification rows and never uses Blizzard Scrolling Combat
Text.

![Simple Scrolling Loot item notifications in game](assets/screenshot.png)

> Current release: 0.10.1.

## Client coverage

The package targets these clients:

- WoW Classic Era, including Hardcore realms (`Interface 11509`);
- Burning Crusade Classic Anniversary Edition (`Interface 20506`);
- WoW Forever (`Interface 16001`).

The package contains separate Vanilla, TBC, and Forever (`Camelot`) TOC metadata
while sharing one Lua implementation. Runtime checks use the loaded TOC flavor,
Blizzard project constants, and the Forever interface fallback, then verify every
critical API before registering loot events. Retail, Mists of Pandaria Classic,
and other clients remain disabled.

Offline Lua and metadata tests cover all three target families. The settings and
positioning workflow introduced in 0.4.0 was confirmed in the current Classic
Era client. Live operation in WoW Forever was confirmed by the user after
testing the beta build, but the exact diagnostic report and complete Forever
loot matrix were not captured. See
[`COMPATIBILITY.md`](COMPATIBILITY.md).

## Features

- **Your Loot Only**: Displays only item loot received by your character; party
  and raid member loot is always ignored.
- **Item Loot Notifications**: Displays item icon, rarity-colored name, and stack quantity.
- **Money Notifications**: Formatted gold, silver, and copper gains with coin icons.
- **Optional Vendor Value**: Shows total vendor sell price for looted items.
- **Optional Auctionator Value**: Replaces vendor value for selected item
  qualities with an **AH** estimate for the looted stack.
- **Optional Bag & Bank Counts**: Shows separate non-zero quantities of the
  looted item held in bags and bank.
- **Standalone Rendering**: Completely independent frame rendering (does NOT rely on Blizzard Scrolling Combat Text or `CombatText_AddMessage`).
- **Simple Positioning**: Click **Move Notifications**, drag the visible box,
  and click **Finish Moving**.
- **Customizable Appearance & Animation**: Adjust font size, icon size, maximum width, scroll direction (UP/DOWN), duration, travel distance, opacity, max visible rows, and optional static mode.
- **Optional Item Interaction**: Enable normal item tooltips and standard modified item-link clicks without intercepting the mouse by default.
- **Background Styling**: Enable a Blizzard-styled rounded-corner frame and
  adjust its opacity.
- **Untouched Loot Window**: Never hooks, hides, or otherwise changes the Blizzard loot window.
- **Diagnostic Compatibility Probe**: Included `/ssl debug api` command to verify client API compatibility.

## Slash Commands

You can use `/ssl`, `/ssloot`, or `/simplescrollingloot`:

- `/ssl`, `/ssloot`, or `/simplescrollingloot` - Open options window
- `/ssl on` - Enable addon
- `/ssl off` - Disable addon
- `/ssl test` - Display test/preview notifications
- `/ssl unlock` - Show and move the notification position
- `/ssl lock` - Finish moving notifications
- `/ssl reset` - Reset configuration to default settings
- `/ssl debug` - Toggle debug logging
- `/ssl debug api` - Print client API compatibility report
- `/ssl help` - Show slash command help

## Installation

Extract the `SimpleScrollingLoot` directory into your World of Warcraft
installation folder:

```text
World of Warcraft/<client>/Interface/AddOns/
```

Restart WoW or reload UI with `/reload`.

## Windows deployment

The shared deployment tool is maintained in the separate local
`/home/msminipc/projects/wow-addon-deployer` repository. Run it through
`/home/msminipc/bin/deploy-wow-addons-pc` on MINIPC. It tests and validates the
registered addons before synchronizing their runtime files and does not touch
WoW SavedVariables. Do not restore a private deploy-script copy in this addon
repository; client targets and compatibility flags are maintained centrally.

## Configuration

Open settings with `/ssloot`. The panel separates everyday choices from
advanced controls:

- **General** chooses what appears and which item qualities are shown. Disable
  **Show login message** at the bottom of this tab to hide the startup chat hint.
- **Item Prices** selects a price source for each item quality.
- **Appearance** controls icons, font, text size, overall size, and background.
  **Text effect** offers the Blizzard default, no effect, a shadow, a thin
  outline, or a thick outline. It applies to all notification text and works
  with **Show a background** turned off. Use **Text effect strength** (1–5) to
  increase shadow offset or outline thickness.
- **Movement** controls placement, direction, duration, and maximum visible notifications.
- **Advanced** contains width, travel distance, fade-out time, spacing, optional
  mouse interaction, transparency, diagnostics, and reset.

Controls use short labels, provide help on hover, and take effect immediately.
Tabs fit the available panel width, and pages scroll when space is limited
inside Blizzard Settings.
Turning the addon off disables notification settings; the master switch and
diagnostics remain available. Preview and position actions sit together.
Use **Preview Notifications** at any time. To change the starting position,
click **Move Notifications**. The settings window closes so the blue box is
unobstructed. Use **Test Notifications** as often as needed, drag the blue box
into place, and click **Save** to lock it and return to settings.

### Item prices

Open **/ssloot > Item Prices** and choose one source per quality.

| Choice | Displayed value |
| --- | --- |
| **No price** | Price field hidden |
| **Vendor price** | Merchant sell price |
| **Auctionator AH price** | Saved AH price, with a blank price field when unavailable |
| **AH with vendor fallback** | Saved AH price, or merchant sell price when unavailable |

Prices are off for all qualities on a fresh install. Existing vendor and AH
preferences are carried over to the corresponding rows. Select **All qualities**
in **General > Minimum item quality** to include gray loot.

For AH prices, enable [Auctionator](https://www.curseforge.com/wow/addons/auctionator).
Existing saved prices work immediately, and item searches can save new prices.
If your Auctionator client offers Autoscan, open **Auction House > Auctionator
> Open Addon Options > Basic Options** and enable **Run autoscan when Auction
House is opened**. For a manual refresh, use **Auction House > Auctionator >
Full Scan**. A full scan is optional.

An **AH** value is Auctionator's last recorded lowest buyout per unit multiplied
by the looted amount. With no suitable listing in a recent scan, an item's saved
price can be older. Bind-on-pickup and quest-bound items follow the selected
merchant pricing option.
Simple Scrolling Loot reads the existing database while you loot and uses fresh
scan data for subsequent notifications as Auctionator updates it.
With item notifications enabled, **Preview Notifications** displays four
fixed items from Common through Epic. Their prices follow the same settings
and Auctionator data as looted items. The minimum quality and maximum row
settings apply to live loot.

## Support

Report a reproducible issue at
https://github.com/Sukecz/SimpleScrollingLoot/issues. Include your WoW version,
locale, exact loot scenario, and `/ssloot debug api` output. Do not include
account, API, or authentication secrets in a report.

## Releases

Every push and pull request runs Lua 5.1 syntax, regression, and TOC consistency
checks. Only version tags in the form `v*` package and upload a build to
CurseForge project `1624616` and create a matching GitHub release. Tags
containing `alpha` or `beta` publish that release type; other version tags
publish a Release.

Before creating a release tag, add a repository Actions secret named
`CF_API_TOKEN` with a CurseForge author upload token. The token is never stored
in this repository. Only publish a Release after testing it in the intended WoW
client.

## License

MIT License
