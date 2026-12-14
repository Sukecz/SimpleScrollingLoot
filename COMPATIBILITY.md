# Compatibility

Simple Scrolling Loot 0.10.1 uses one Lua implementation with client-specific TOC
metadata.

Version 0.10.1 updates the Auctionator setup text. The existing TOCs target
Classic Era `1.15.9`, TBC Anniversary `2.5.6`, and WoW Forever `1.60.1`.
Lua 5.1 and clean package checks passed. In-game verification of the updated
help layout remains pending.

Version 0.10.0 adds a price source per item quality and a fixed item preview.
Lua 5.1 checks cover clean settings, legacy migration, Auctionator availability,
vendor fallback, stack prices, and preview ordering. The installed deployment
targets were Classic Era `1.15.9.70576` and WoW Forever `1.60.1.71346`, both
later than the July 2026 UI updates. A full live pass for the final pricing
controls, Hardcore, TBC Anniversary, and non-English locales remains pending.

Version 0.9.0 adds configurable text effects. Offline rendering, migration,
fallback, and TOC checks passed. The feature was deployed to Classic Era
`1.15.9.70576` and WoW Forever `1.60.1.71139`. The manual text-effect checks,
live loot and locale testing, and testing in TBC Anniversary remain pending.

Version 0.8.0 adds an optional startup chat message. Offline preference/default,
upgrade, and reload-persistence checks passed. Manual checkbox layout and startup
checks remain pending; this release adds no newly verified live build or locale.
The existing interface metadata and historical verification below are unchanged.

## Manual check for Auctionator prices

- Enable Auctionator and check that **Auctionator prices** reports **OK** in
  `/ssloot debug api`. Populate the price for a test item through an Auctionator
  search or a Full Scan.
- Open **Item Prices**. Set **Common (white)** to **Vendor price** and
  **Uncommon (green)** to **Auctionator AH price**. Run **Preview Notifications**
  and verify the merchant price for Heavy Leather and the **AH** price for the
  recipe when Auctionator has a value. Compare each value per unit multiplied
  by the preview quantity. Switch **Common (white)** to **No price** and
  verify the same four items appear in the same order.
  Check real loot with a common stack and a tradable green drop.
- Compare **Auctionator AH price** and **AH with vendor fallback** with a
  bind-on-pickup drop or a drop with no known AH price. The former shows a
  blank price field and the latter shows the merchant price when available.
- Select **Poor (gray)** and **Minimum item quality > All qualities** to check
  gray loot with a listing in Auctionator. Reload and verify the quality
  selections persist. With Auctionator disabled, verify vendor pricing still works.

## Manual check for text effects

- Open `/ssloot` and go to **Appearance**. Turn off **Show a background**.
- Run **Preview Notifications** over a bright part of the world. Try every
  **Text effect** and verify that changing it also updates visible rows.
- Compare **Text effect strength** at 1 and 5 for Shadow, Outline, and Thick
  outline. Verify the slider is disabled for **Default (Blizzard)** and **None**.
- Compare names, stack sizes, bag/bank counts and prices. Enable their controls
  in **General** to show them. Enable **Show looted money** to check coin amounts.
- Switch fonts with an effect selected, then select **Default (Blizzard)** to
  verify the original look returns. Select an outline and strength, run
  `/reload`, and check that both persist and appear when looting an item.

## Client verification

Version 0.7.0 adds built-in and optional LibSharedMedia font selection. Offline
font and fallback checks passed. Live font rendering, selection persistence,
and provider disable/re-enable checks remain pending on each client family;
prior live confirmations below do not verify the new font controls.

| Client family | TOC | Interface | Offline checks | Live verification |
| --- | --- | ---: | --- | --- |
| WoW Classic Era | `SimpleScrollingLoot.toc` | 11509 | Passed | Settings and positioning confirmed; full loot matrix pending |
| WoW Classic Hardcore | `SimpleScrollingLoot.toc` | 11509 | Passed; shares the Era client | Pending |
| Burning Crusade Classic Anniversary | `SimpleScrollingLoot_TBC.toc` | 20506 | Passed | Pending |
| WoW Forever | `SimpleScrollingLoot_Camelot.toc` | 16001 | Passed | User-confirmed live test passed; exact report and full matrix not captured |

The Forever interface value was verified on 2026-09-17 against build
`1.60.1.69893`, current maintained addon metadata, and the CurseForge Forever
game version. Interface metadata and offline checks are not proof of runtime
compatibility.

Version 0.4.0 received user confirmation for its redesigned settings,
notification preview controls, and positioning workflow in the current Classic
Era client. Version 0.5.0 adds a repeatable test-notification action to that
positioning mode and passed offline validation. The exact `/ssloot debug api`
output was not captured, and the complete compatibility matrix below was not
rerun. Before claiming full live compatibility, record the exact report and
test at least:

- addon startup and settings on each client family;
- single and stacked item loot;
- cached and uncached item data;
- money loot in both observed event orders;
- upward, downward, and static notifications;
- anchor movement, reset, and persistence;
- optional tooltip and modified item click;
- one non-English client locale;
- normal, automatic, group, quest, gathering, fishing, container, full-bag,
  and combat loot behavior.

For future Forever compatibility reports, capture `/ssloot debug api`, then
verify addon startup, the settings panel, one single item, one stack, one
positive money gain, an uncached item, preview/position controls, and the
absence of blocked or taint errors. APIs and interface numbers may change with
later client updates.

The addon never hooks, hides, closes, or unregisters events from Blizzard's loot
window. This keeps confirmation, group-loot, quest, and protected UI behavior
under Blizzard's control.
