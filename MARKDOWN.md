You are assisting with the development of **Satchel**, a modular, multi-client World of Warcraft bag replacement addon (supporting Retail/Midnight, Classic variants, and custom/private clients like WoW Forever `16001`).

### 1. Project Architecture & What We Are Doing
* **Core Concept:** Satchel intercepts Blizzard's default bag functions (`ToggleAllBags`, `OpenBackpack`, `ToggleBag`, etc.) and replaces them with customizable, multi-container bag windows organized into **Sets** (e.g., `Set1`) and **Views** (individual bag frames like `SatchelFrame` and `SatchelContainerFrameN`).
* **True Table-Driven Dispatch:** All subsystems (`Utils`, `Debug`, `Frames`, `QuestItems`, `Settings`, `Config`, `Blizz`, `Layout`, `Snap`, `Bag`, `Skin`, `Command`, `Core`) route actions through central lookup tables (`*_ROUTES`) invoked via single-letter table arguments (e.g., `Satchel_BagUtils( { "bag", "show" } )`). Unknown routes or invalid argument types must fail loudly via `assert(...)` rather than silently falling through.
* **Multi-Client Compatibility:** Always check modern namespaces (`C_Container`, `C_QuestLog`, `C_AddOns`, `C_NewItems`) first and provide clean fallbacks to legacy global APIs (`GetContainerNumSlots`, `GetAddOnMetadata`, etc.).
* **Combat Lockdown & Security:** Item buttons inherit `SecureActionButtonTemplate` (`type2 = "item"`) so right-clicking items works natively without tainting `UseContainerItem()`. Container visibility toggling in combat is handled via a restricted `SecureHandlerClickTemplate` proxy (`SatchelSecureToggleButton`) bound to bag keybinds, while layout/geometry/re-anchoring changes are strictly guarded by `not InCombatLockdown()`.

### 2. Current Roadmap & What We Want to Do Next
1. **Verify Combat & Snapping Behavior:** Confirm zero `ADDON_ACTION_BLOCKED` errors when toggling bags or using items mid-combat, and verify portrait-aware magnetic edge-to-edge snapping (`Snap.lua`).
2. **Bag Set(#) & Auto-Reconciling Unassigned Bags (`Config.lua`, `Bag.lua`, `Settings.lua`):**
   * Ensure every equipped bag (such as a newly equipped Reagent Bag on WoW Forever) is automatically reconciled into a managed Set/View definition rather than rendering in an unmanaged ad-hoc frame, giving every skinned bag full settings control (columns, scale, title, independent opening, and saved coordinates).
   * Add direct Set(#) switching/toggling via `/satchel set <#>` and/or keybindings.
3. **Container Management in Settings (`Settings.lua`):**
   * Add a "Delete Container" / Merge View button to merge split containers (`#2`, `#3`, etc.) back into the main container.
   * Add an explicit "Set Active" button or live preview when editing non-active sets.
4. **Snapping & Bag QoL Enhancements:**
   * Add `/satchel snap` slash command routing in `Command.lua` and optional screen-edge (`UIParent`) snapping in `Snap.lua`.
   * Implement an item search box (using the existing `button.searchOverlay` frame), a bag sort/cleanup button (`C_Container.SortBags`), and bank/reagent bank support (`BANKFRAME_OPENED`).

### 3. Strict Coding Style, Syntax, and Indentation Rules
You MUST adhere to these exact formatting rules in every code block you generate:
* **Indentation:** Strictly **5 spaces** per indentation level. Never use tabs or 2/4 spaces in Lua files.
* **Parentheses & Bracket Padding:** Always include single spaces inside control structures, function signatures, function calls, table constructors, and dynamic table indexing:
  * `if ( cond ) then` / `elseif ( cond ) then`
  * `for k, v in pairs( tbl ) do`
  * `function Satchel_ExampleUtils( e )` / `local function __helper( arg1, arg2 )`
  * `func( arg1, arg2 );` and `tbl[ key ]`
* **Argument Unpacking:** Prefer `local a1, a2, a3 = unpack( tbl );` at the top of route handlers rather than hardcoded numeric array indexing.
* **Semicolons:** End every statement, variable assignment, `return`, and closing brace of a table or anonymous function assignment with a semicolon (`;`).
* **Nested Anonymous Function Callbacks:** When passing an anonymous function as an argument to another function (e.g., `SetScript`, `hooksecurefunc`, `UIDropDownMenu_Initialize`), keep the closing `end` at the inner block's indentation level and place the closing `);` on its own new line aligned with the outer call:
  ```lua
  region:SetScript( "OnClick", function( self )
       -- body indented 5 spaces deeper
       end
  );
  ```
* **Naming Conventions:**
  * File header: `local AddOnName, AddOnTable = ...` on line 1.
  * Public dispatchers: `Satchel_<Module>Utils( <firstLetter> )` (e.g., `Satchel_BagUtils( b )`).
  * Private local helpers: double-underscore camelCase (`local function __helperName()`).
  * Custom frame properties: `frame.__satchelPropertyName`.
  * Constants & route tables: `UPPER_SNAKE_CASE` (`SNAP_THRESHOLD`, `BAG_ROUTES`).
  * Debug logging: `Satchel_PrintUtils( { "com", "<level>", "<Category>.<Function>", "<Message>" } );`.
* **Output Constraints:** Keep every individual code block strictly **under 240 lines** (split larger files cleanly into numbered parts at logical boundaries) and always specify the exact file name and line/section placement for edits.




Based on the full codebase you uploaded, here is a complete audit of Satchel (v0.1-r45)—covering broken wiring, missing Blizzard bag mechanics, multi-client gaps, and UX/QoL omissions.

1. Broken Wiring & Incomplete Implementations (Code Already Exists, Half-Hooked)


Area	What Exists in Satchel	What Is Missing / Broken
Search Filtering	Satchel.xml defines searchOverlay and Layout.lua checks info.isFiltered.	No Search EditBox widget on SatchelFrame or ExtraBagFrames, and Core.lua does not register INVENTORY_SEARCH_UPDATE.
Item Lock Desaturation	Layout.lua:55 calls SetItemButtonDesaturated(button, info.isLocked).	Core.lua does not register ITEM_LOCK_CHANGED (or ITEM_UNLOCKED), so dragging/splitting/mailing an item won't gray out the slot until a full BAG_UPDATE_DELAYED fires.
Send Mail Right-Click	Layout.lua:177 checks MailFrame:IsShown() to clear type2.	In Classic & Retail, MailFrame is shown even while viewing the Inbox tab—right-clicking an item while on the Inbox tab tries to attach/use improperly instead of checking SendMailFrame:IsShown(). Also missing AccountBankPanel (Warband Bank).
Live Tooltip Refresh	ContainerFrameItemButtonTemplate handles OnEnter tooltips.	__updateItemButton (Layout.lua:51) never checks if ( GameTooltip:GetOwner() == button ) then button:GetScript( "OnEnter" )( button ); end, so tooltips don't update live when stacks change or cooldowns finish while hovering.
Extra Container Status Bars	Bag.lua:258 creates StatusBar.FreeSlots on ExtraBagFrames.	ExtraBagFrames is missing the SmallMoneyFrameTemplate (MoneyFrame) that SatchelFrame has in Satchel.xml:105 (or an option to show/hide it).
MicroMenu / Bag Bar Sync	Blizz.lua intercepts ToggleAllBags, OpenBag, etc.	Never updates MainMenuBarBackpackButton or CharacterBag0Slot–3Slot checked/highlight states when Satchel opens or closes.


2. Missing Core Blizzard Bag Features

• Item Cooldowns (BAG_UPDATE_COOLDOWN):
	• Core.lua never listens to BAG_UPDATE_COOLDOWN, and Layout.lua never calls C_Container.GetContainerItemCooldown( bagID, slotID ) + CooldownFrame_Set(). Hearthstones, potions, trinkets, and engineering gadgets show no cooldown swipe.
• Bag Auto-Sort / Clean Up Button (C_Container.SortBags):
	• No sort button in the container header and no /satchel sort route in Command.lua.
• Merchant Junk Coin Overlay (JunkIcon):
	• Core.lua already listens to MERCHANT_SHOW / MERCHANT_CLOSED, but Layout.lua never displays a vendor coin icon on poor-quality (quality == 0) sellable (not info.hasNoValue) items.
• Equipment Upgrade Indicator (UpgradeIcon):
	• Missing IsContainerItemAnUpgrade( bagID, slotID ) check (with UNIT_INVENTORY_CHANGED / PLAYER_SPECIALIZATION_CHANGED events) to flag gear upgrades.
• Watched Currency / Token Bar (BackpackTokenFrame):
	• No currency tracker bar along the bottom of the main frame for watched tokens (C_CurrencyInfo.GetBackpackCurrencyInfo).
• Per-Bag Filter & Cleanup Flags (C_Container.SetBagSlotFlag):
	• No UI to assign bag categories (Equipment, Consumables, Trade Goods, Junk) or exclude specific bags from sorting (LE_BAG_FILTER_FLAG_IGNORE_CLEANUP).

3. Multi-Client Compatibility Gaps (Satchel.toc Lists Retail, Midnight, MoP, Cata, Wrath, TBC, Classic Era, Forever)

• Keyring Support (Classic Era 11509 / TBC 20506 / Wrath 30405):
	• Skin.lua:68 defines a "Keyring" skin, but Config.lua (Satchel_GetInventoryBagIDs) never includes KEYRING_CONTAINER (-2) and Blizz.lua does not hook ToggleKeyRing().
• Bank / Reagent Bank / Guild Bank Replacement:
	• Currently Satchel only replaces player inventory bags (0..4 + ReagentBag). There is no Bank container support yet (BANKFRAME_OPENED only refreshes item borders).
• Legacy GetItemInfo / GetContainerItemCooldown Fallbacks:
	• QuestItems.lua:99,102 calls global GetItemInfo() directly without a C_Item.GetItemInfo wrapper (unlike Layout.lua:147, which properly checks C_Item.GetItemInfo first). On 120100 / 16001 clients where legacy globals are deprecated or removed, QuestItems.lua can fail on uncached item name lookups.
• Battle.net / Addon Compartment & Escape -> Options Integration:
	• No Settings.RegisterCanvasLayoutCategory entry in Blizzard's AddOn Options panel and no minimap/compartment launcher button—users can only open settings via portrait click or /satchel config.

Recommended Priority Order to Tackle Next

1. Quick Bug & Event Fixes (Core.lua, Layout.lua, QuestItems.lua): Add BAG_UPDATE_COOLDOWN, ITEM_LOCK_CHANGED, live tooltip refresh, SendMailFrame check, and C_Item.GetItemInfo wrapper in QuestItems.lua.
2. Header Bar Controls (Satchel.xml, Bag.lua, Layout.lua): Add the Search Box (wiring up your existing searchOverlay) and Sort Bags button.
3. Slot Visual Polish (Layout.lua): Add Merchant Junk Coins and Gear Upgrade Arrows.
4. Keyring & Bank Expansion (Config.lua, Bag.lua, Blizz.lua): Add Classic Keyring (-2) and Bank replacement views.
Which bucket do you want to tackle first?
Bucket 1: Event & Bug Fixes (cooldowns, item locks, live tooltips, SendMailFrame, C_Item.GetItemInfo)Bucket 2: Search Box + Sort Button in the container headerBucket 3: Junk Coins + Upgrade Arrows on item slotsBucket 4: Keyring & Bank container support
