# Combat feedback and shop controls

A player saying “I can’t tell what my gear did” may need several answers. Search [one question at a time](../tests/hud-queries.json) and check the result during play.

## Read a fight

| Player question | Term | What to verify |
| --- | --- | --- |
| Which item gave me this shield? | Effect source | Identify the item or ability and the character who applied it. Show the recipient separately. Try two items that grant the same shield. |
| Did a hit trigger my passive? | Activation alert | Give one brief signal when it fires. If the effect stays active, keep its icon visible without repeating the alert. |
| Which effects are still active? | Status effect display | Show the remaining time or stack count where applicable. Remove an expired effect even if its ability is still recharging. |
| When can I use the move again? | Cooldown indicator | Watch the timer reach zero. Check other requirements, such as stamina, before marking the move usable. |
| Why can’t I see an enemy? | HUD occlusion | Move the camera until a nameplate crosses an attack. Try moving or fading the label while keeping its meaning clear. |
| Why can’t I read the names? | Label collision | Separate overlapping labels and keep each one associated with the right character or stall. |

Unreal Engine exposes the [source object and instigator](https://dev.epicgames.com/documentation/unreal-engine/API/Plugins/GameplayAbilities/FGameplayEffectContext) separately. Blizzard illustrates [ability alerts and effect timers](https://news.blizzard.com/en-us/article/24226697/the-cooldown-manager-and-future-updates). Compare [visibility constraints in a 3D scene](https://sites.cs.ucsb.edu/~holl/pubs/bell-2005-springer.pdf) with [collision detection between labels](https://docs.mapbox.com/help/dive-deeper/optimize-map-label-placement/).

## Browse a market with a controller

1. Walk up to a stall. A **contextual prompt** names the available action. **World-space UI** anchors a sign to the scene. Check [what can obscure a widget](https://dev.epicgames.com/documentation/en-us/unreal-engine/widget-components-in-unreal-engine) as the camera moves.
2. Remap the interaction button. The **input glyph** should match the [current binding](https://partner.steamgames.com/doc/api/ISteamInput). A **button legend** can group [button hints](https://dev.epicgames.com/documentation/unreal-engine/using-the-common-bound-action-bar-in-unreal-engine) with clear labels for Browse, Buy and Back.
3. Open the shop with the same button used to buy. Check **input consumption** so entering the shop takes only one action. [CommonUI input handling](https://dev.epicgames.com/documentation/en-us/unreal-engine/commonui-input-technical-guide-for-unreal-engine) describes how menus receive controller input.
4. Inspect an item and close the details. **Focus return** determines which control receives the next input. **Selection retention** keeps the same item chosen if the list changes. Compare [focus and selection](https://www.w3.org/WAI/ARIA/apg/patterns/listbox/) and test [stable item IDs](https://www.ag-grid.com/javascript-data-grid/data-update-row-data/) when the vendor restocks.
5. Use **Back** to return to a previous screen. Use a [cancel action](https://learn.microsoft.com/en-us/windows/win32/uxguide/win-dialog-box) to abandon a pending purchase. Verify that leaving after browsing preserves the player’s coins and inventory.
6. Before an irreversible purchase, show the exact item, quantity and total. Make the **confirmation dialog** easy to decline. Consider [placing focus on Cancel](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/) and provide an alternative to holding a button. [Xbox Accessibility Guideline 115](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/115) covers purchase review, confirmation and recovery.

## Test a shared screen

Try [these questions](../tests/clarity-queries.json) with two players, then four. Use different starting counts so swapped panels are easy to spot.

- A **per-player HUD** shows one player's own charges, health or ammo. Spend a charge and check that only the matching count changes. A **party list** shows the group together. Check the [relationship between a player and their HUD](https://dev.epicgames.com/documentation/unreal-engine/gameplay-framework-quick-reference-in-unreal-engine).
- Give a teammate a shield while a second item boosts their speed. Check the **recipient** of each effect and its [source object](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/GameplayAbilities/FGameplayCueParameters). An **activation alert** identifies what just fired. A **combat log** lets players review both events later.
- If the icons cover an approaching enemy, check **HUD occlusion**. If a menu cursor covers dialogue, check **UI overlap**. Move the cursor away. Letters that still disappear at a [panel boundary](https://dev.epicgames.com/documentation/unreal-engine/clipping-for-umg-widgets-in-unreal-engine) suggest **text clipping**. Compare [examples of overlapping and clipped text](https://www.w3.org/WAI/WCAG22/Techniques/failures/F104.html).
- For **vertical spacing**, check the gap between the title and the first menu option at larger text sizes. Keep related choices close enough to [read as a group](https://www.carbondesignsystem.com/building-blocks/foundations/spacing/overview). Check **line height** inside a paragraph and **padding** inside each button separately.
