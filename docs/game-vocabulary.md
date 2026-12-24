# Game vocabulary

Start with what happened, when it happened and what you wanted instead. QuickVocab searches the [shared glossary](../glossary/concepts.json) for terms, aliases and words in descriptions or examples. A match suggests a way to describe the problem. Check that it fits before choosing a fix.

## From a symptom to a request

| What you notice | Term to try | A request you could give an agent |
| --- | --- | --- |
| I press jump just before I land and nothing happens. | Jump buffering | Buffer a jump pressed just before landing. Trigger it once as I touch down. |
| I press jump just after walking off an edge and fall. | Coyote time | Add a short grace period for jumping after leaving a ledge. |
| My feet glide across the floor while I run. | Foot sliding | Match the running stride to actual movement speed. |
| I let go of the stick and keep sliding forward. | Deceleration | Increase braking after I release the stick and keep top speed unchanged. |
| The music drowns out the voices. | Ducking | Lower the music while characters speak and bring it back smoothly afterward. |

When the description is ambiguous, keep the original symptom in the request. For example, “the camera moves on its own” could mean stick drift, automatic recentering or a scripted camera move. The useful detail is what the player was doing when it started.

## Companions, gear and attacks

Start with the action the player wants to test. “Hold a weapon” usually means **Equip**. If a sword is already equipped but floats beside the hand, check its **Bone socket**. If the player is holding the attack button, check what happens on the first press, during the hold and on release.

| Player request | Terms to look up | What to check |
| --- | --- | --- |
| Let me try a companion before I hire one. | Practice mode, AI companion, Companion recruitment | Compare the roster and balance before the trial, after leaving and after confirming a hire. |
| Teach my pet a new move. | Pet training, Companion commands | Learn the ability, issue an order and verify which target the pet chooses. |
| Show me how the armor looks first. | Equipment preview, Equip | Close the preview and verify the original outfit remains. Confirm a change and check the equipped slot. |
| Put the sword away but keep it equipped. | Sheathe weapon, Draw weapon | Check that drawing the weapon again uses the same item and keeps its upgrades. |
| Let me tap for quick swings while the big hit recharges. | Quick attack, Cooldown, Attack speed | Count swings for separate taps and check when the stronger attack becomes available again. |
| I want one big hit when I release the button. | Charged attack, Tap versus hold | Try a short tap and a longer hold. Check when each strike lands and how many occur. |
| Keep swinging while I press the button. | Hold to repeat, Auto-attack | Compare holding and releasing the button with selecting a target and releasing all controls. |
| Keep going until the boss dies. | Boss encounter, Boss phase, Time to kill | Distinguish a phase change from victory. Measure fight duration only if the player asks for it. |

The [companion and combat checks](../tests/companion-queries.json) include short commands and longer descriptions. For a request that mentions both a time limit and movement, check the **Loot window** separately from what happens when it ends.

### When a companion gives you room to breathe

“Get those enemies off me” describes **peel**. Decide how the companion protects its ally. **Knockback** pushes attackers. A **fear effect** makes them flee under their own movement. A **stagger** can interrupt a strike while leaving the enemy within reach. Compare [how teams describe peel](https://dignitas.gg/articles/blogs/league-of-legends/2028/the-art-of-peeling-an-unappreciated-technique) with [the movement caused by fear](https://wiki.guildwars2.com/wiki/Fear).

For “the pet should help when I get surrounded,” specify how many pursuers count, how close they have to be and which attacks can still land. Try it once near a wall. Check the **ability trigger** and **cooldown** independently. Keep the response readable with **reduced flashing** enabled. [Xbox accessibility guidance](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/118) covers testing visual effects.

Recruitment, taming and issuing orders describe different choices. A player might free a captive to earn its trust, [tame a wild creature](https://wiki.guildwars2.com/wiki/Pet) or tell a companion already in the party to stand guard. Try the [companion response queries](../tests/companion-response-queries.json) to compare them.

## Blocking, attack timing and extra swings

“Blocking a larger enemy can stun me” involves several checks. Keep the person who gets stunned explicit. **Blocking** stops or reduces a hit. **Blockstun** is the defender’s brief loss of control after a block. An **On-block effect** can target either fighter. **Self-stun** is a consequence of the acting character’s own move.

To test “give me a 50% risk of stunning myself on a held block against a larger attacker,” keep the eligibility check separate from the roll.

1. Check whether the defender actually blocked the hit and spent stamina. Treat a timed **Parry** as a separate outcome.
2. Compare both characters’ **Collider size** in world units. Decide which measurement defines “larger.” For a height rule, try shorter, equal-height and taller attackers. Changing the hat alone should leave the result unchanged.
3. If the hit qualifies, roll the **Proc chance** once for the defender. A 50% chance allows consecutive successes or failures. Check the number of rolls separately from the number of stuns.

| Player report | What to measure |
| --- | --- |
| The heavy has a 1.4-second cooldown. Let me jab meanwhile. | Time the **Cooldown** from the agreed start event. Try the heavy just before and just after it expires. Check that a **Quick attack** can still start during that wait. |
| I pressed attack just before my last swing ended. | An **Input buffer** stores a recent press until the move is legal. Test one early press, an expired press and a held button. A **Cancel window** lets a new move interrupt the current one. |
| Make consecutive swings smoother. | Check **Combo** order, **Attack speed** and **Recovery**. For a visible snap between poses, adjust **Animation blending** while checking that hit timing stays the same. |
| The button feels unresponsive. | A valid press that never reaches the action is a **Dropped input**. For a late response, measure **Input latency** from the press to the first visible change. Check first that the move is available. |
| The hit should feel instant. | Measure **Startup** from the move starting to its first possible hit. Keep enough **Anticipation** to read the action. If contact is on time but sound or sparks lag, check **Damage feedback**. |
| I tapped once and got a second swing. | Trace the **Press trigger**, any queued action and the **Release trigger**. Check that each queued press runs at most once. Test **Hold to repeat** separately. |

Use the [guard and timing questions](../tests/guard-queries.json) to try each symptom separately.

The [stamina guide](https://en.bandainamcoent.eu/code-vein/news/join-the-revenants-code-vein-available-now-on-ps4-x1-and-pc-digital) covers guard costs. Compare [an effect on the attacker after a block](https://us.diablo3.blizzard.com/en-us/item/shield/) with [a self-stun on the acting character](https://www.leagueoflegends.com/en-gb/news/game-updates/patch-11-22-notes/). Epic documents [scaled capsule measurements](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Runtime/Engine/UCapsuleComponent/GetScaledCapsuleSize) and [effect probability](https://dev.epicgames.com/documentation/en-us/unreal-engine/gameplay-effects-for-the-gameplay-ability-system-in-unreal-engine). The size threshold and percentages in these examples are design choices.

For timing, see [ability cooldowns](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/GameplayAbilities/UGameplayAbility), [input buffering and attack chains](https://www.ubisoft.com/en-us/game/for-honor/news-updates/3Dg7fbwHqvHF7oXpKLhBD8), [anticipation](https://www.animationmentor.com/blog/anticipation-the-12-basic-principles-of-animation/) and [animation transitions](https://dev.epicgames.com/documentation/en-us/unreal-engine/transition-rules-in-unreal-engine). Trace [input events and missed keys](https://docs.godotengine.org/en/stable/tutorials/inputs/input_examples.html), [presses](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/EnhancedInput/UInputTriggerPressed) and [releases](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/EnhancedInput/UInputTriggerReleased) before checking [display latency](https://dev.epicgames.com/documentation/unreal-engine/lowlatency-frame-syncing-in-unreal-engine?lang=en-US).

### One button, two defenses

For “tap to parry, hold to guard”, ask when the [input](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.14/manual/Interactions.html) takes effect. **Tap versus hold** distinguishes actions by press length. A **Parry window** can also start on the initial press and turn into **Blocking** while the button stays down. Try a short tap, a sustained hold and an incoming hit just outside the window. Check any **Proc chance** only on eligible hits.

When both attacks land, record a **Trade**. Check each fighter for **Stagger**. Watch each player’s [attack tell](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) before impact and whether either swing continues through damage during **Armor frames**.

### A limp, a slow or a lost limb

Check [limb damage](https://bethesda.net/en-US/news/fallout-76-gone-fission-release-notes) on the affected arm or leg. A [limp animation](https://research.nvidia.com/labs/sil/projects/ardy/) changes the walk. Time a fixed distance to test **Movement slow**. Check [dismemberment](https://blog.playstation.com/2026/08/25/onimusha-way-of-the-sword-interview-demo-update-detailed-new-trailer-revealed/) only if the limb is removed. For a temporary injury, time the [effect duration](https://dev.epicgames.com/documentation/unreal-engine/gameplay-effects-for-the-gameplay-ability-system-in-unreal-engine?lang=en-US), repeat the hit to check **Duration refresh** and watch the [blend back to a normal walk](https://dev.epicgames.com/documentation/en-us/unreal-engine/locomotion-based-blending-in-unreal-engine).

If an injured leg disappears while both legs are still equipped, check [component visibility](https://dev.epicgames.com/documentation/en-us/unreal-engine/BlueprintAPI/Rendering/SetVisibility). Inspect the thigh, boot and attached armor in the frame before impact, the first injured frame and the first step after recovery.

### Recognizing a stun

For “I can barely tell when I’m stunned,” check **Status effect display** and **Haptic feedback**. Combine a shape and text with an optional vibration so players can recognize the effect [through more than one channel](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/103). For “I can move while the timer still says I’m stunned,” compare the last blocked input, the first accepted one and the [remaining effect duration](https://dev.epicgames.com/documentation/en-us/unreal-engine/gameplay-effects-for-the-gameplay-ability-system-in-unreal-engine). Check the same timing after a pause and at reduced game speed.

### Walking through town together

Try leaving a shop and finding the next one. Signs and landmarks support [wayfinding](https://book.leveldesignbook.com/process/blockout/wayfinding). A trail offers **Navigation assistance** and a **Quest marker** identifies a destination. Check whether a roof fades or [the camera moves](voice-vocabulary.md) when a player walks behind it.

When the party separates, [group framing](https://docs.unity3d.com/Packages/com.unity.cinemachine@3.1/manual/CinemachineGroupFraming.html) adjusts one shared shot. [Dynamic split screen](https://baldursgate3.game/news/community-update-28-closed-beta_119) separates the views and can merge them again when the players regroup. Try spreading out and regrouping. The [combat and exploration questions](../tests/field-queries.json) cover both cases.

## Spear attacks and image quality

For “stabbing with a spear,” check **Thrust**. Test an enemy straight ahead and one beside the player at the same distance. For a sideways **Sweeping attack**, check the **Attack arc**. Use **Cleave** to specify whether one swing can damage several targets.

“Grainy movement” describes a symptom. Compare the same scene with a fixed camera, a slow pan and a moving character. Change one setting at a time.

| What you see | Term to check | How to tell |
| --- | --- | --- |
| Fine speckles across the picture | Film grain | Toggle grain on the same view. If the noise remains, look for another source. |
| Fine edges sparkle as the camera moves | Shimmering | Follow a thin fence or grass blades during a slow pan, then stop. |
| Diagonal edges look like stairs | Aliasing | Inspect a still frame, then compare anti-aliasing settings. |
| A moving object smears in the direction of travel | Motion blur | Compare the same motion with blur disabled. |
| Previous poses linger behind a character | Ghosting | Step through consecutive frames and look for fading copies. |
| Bright or dark outlines surround crisp edges | Image sharpening | Lower sharpening and compare edge contrast and visible noise. |

## What feels blocky?

Compare a hit, a miss and a blocked attack at the same camera distance. “Spear hits feel blocky” could describe the response at contact, a stiff change of pose or the shape of the sparks. Keep the original wording until the player identifies which one they mean.

| What to check | Terms to try |
| --- | --- |
| The strike lands but feels weightless. Compare the sound and target reaction with the instant of contact. | Damage feedback |
| The stab snaps back to idle. Inspect the transition between poses. | Animation blending |
| Square particles burst from the tip. Step through the effect where the weapon connects. | Hit spark |
| The entire image changes style for a frame. A tint on the target alone is a different cue. | Impact frame, Impact flash |
| The action pauses on contact. Count how many frames the pause lasts. | Hitstop |
| Sparks hide the enemy’s next move. Check whether its windup stays visible in a crowd. | Visual clutter |
| The character has an angular outline even when standing still. Inspect the mesh and intended shapes. | Low-poly model, Shape language |
| The whole picture breaks into visible squares. Compare render resolutions. | Pixelation |

A **Hit marker** tells the player a shot landed. A **Hit confirm** means recognizing a successful hit in time to choose a follow-up. A **Trade** means both opponents landed attacks on each other.

## Which item, and which price?

Check the item in hand (**Active weapon**), the equipped set (**Loadout**) and the spare copies in the **Inventory**. Pick up a second sword and see whether **Auto-equip** changes the active weapon. For “I want my original sword back,” use **Weapon swap** if the player still owns it. If the player sold it, check **Buyback** and verify the recovered copy has the same upgrades.

Check **Purchase price** when the player spends coins and **Resale value** when the shop pays them. For **Sell item**, verify the selected spare leaves the bag and the balance increases once. Check **Item lock** if protected equipment must stay in the bag. **Inventory lock** controls access to the whole menu.

## A timed break for the party

Try increasing **HUD scaling** for numbers too small to read from the couch. For a timer that should stay at the top center, check its **UI anchor** across screen shapes and its position inside the **Safe area**.

Test the end of the **Loot window** while a player is already walking and holding a direction. If players must stop when time runs out, the **Movement lock** needs to halt existing movement and prevent another step. Check the **Ready state** of each player during a **Ready check**. Hold jump across the transition and verify **Input consumption** keeps that press from confirming the new menu.

The [player feedback checks](../tests/player-queries.json) cover these distinctions with short commands and longer questions.

## Finding items and players

For “I can’t tell where the loot is,” start with a single drop, then move a player over it and finally move the camera until the drop leaves the screen. The point where the item becomes hard to find helps identify the change.

| What happened | Terms to check | What to verify |
| --- | --- | --- |
| A drop blends into the floor. | Loot marker, Loot beam, Item label | A symbol, vertical light or name identifies the item. The cue disappears after collection. |
| A player stands on the drop. | Occlusion, Outline shader | Check visibility with another character between the item and camera. |
| A drop moves outside the view. | Offscreen indicator | An edge arrow tracks its direction and clears when the item returns or is collected. |
| A chest looks collectible but does nothing. | False affordance, Set dressing, Interactable | Check whether it is scenery, a container to open or an item to take. Compare its cues with a working example. |
| The item is real but I cannot take it. | Pickup prompt, Pickup radius, Loot ownership | Check the active button, distance and who is allowed to collect it. |

If characters pile up, compare their positions in the world and on screen. **Character separation** concerns physical spacing. When characters stand apart but one hides another, look at **Occlusion** and **Shared camera**. Use a **Player marker** to tell which character is yours. Match its number or shape to the **Party list** so players can check health and **Ready state** from the couch without relying on color alone.

## Sharing resources and powers

| Player request | Terms to try | What to verify |
| --- | --- | --- |
| Give my friend some stamina when I parry. | Resource transfer, Parry | Compare a successful parry with an ordinary block. Check the amount leaving one bar and reaching the other. |
| Let us spend from one meter. | Shared resource pool | Have one teammate spend energy and check the balance everyone sees. |
| Let me use a teammate’s move while connected. | Ability sharing, Tether | Check whose move is available while linked and what happens when the link ends. |
| Give us a bigger boost as our connection grows. | Bond level, Passive ability | Compare two bond levels with the same gear. Check when the automatic bonus starts and stops. |
| Give me special eyes that reveal hidden effects. | True sight, Item identification, Hidden cost | Determine whether the player means an invisible object, an unknown item property or a concealed drawback. |

For several actions in one request, look up each action with its subject and conditions. Keep “when I parry” with the transfer, and keep “can’t pick it up” with the misleading chest. Compare one result per action before considering alternatives. For “let everyone loot, stop movement at zero and wait for everyone to confirm,” check **Loot window**, **Movement lock** and **Ready check** in that order.

The [party and visibility checks](../tests/party-queries.json) include the short commands and longer descriptions.

## What changes hands?

Start with the **Donor** who supplies the part and the **Recipient** who receives it. Track the item, the benefit and the available action separately.

| Request | Terms to check | What to verify |
| --- | --- | --- |
| Give my friend an organ. | Item gifting, Item transfer | After acceptance, locate the same copy in the recipient’s bag. Check both bags if the gift is declined. |
| Wear the organ my friend gave me. | Graft, Equipment slot | Inspect the recipient’s installed part and its effect. Receiving the item and installing it are separate actions. |
| Give us both the boost while I keep the item. | Buff sharing | Check the effect on both characters and verify the original item stays with its owner. |
| Let me use a friend’s move. | Ability sharing | Check who can activate the move, then check what happens when the link ends. |
| Show how strong our connection is. | Bond level, Tether | Compare the bond value with the current link between the two characters. |
| Trigger the bonus when I parry. | Ability trigger, Parry window | Try an early block, a successful parry and a late press. A follow-up strike is a **Riposte**. |

For a **Trade offer**, show both sides of the exchange. Test **Trade confirmation** by changing the offer after one player agrees. Check whether both players review the new terms, and whether declining leaves both inventories unchanged.

In local co-op, check **Controller assignment** first. For a **Shared keyboard**, try both sets of keys at once. Open each player’s **Personal inventory** and test **Input routing** by moving one cursor and confirming one choice while the other menu stays still.

“See hidden buffs with certain eyes” suggests **True sight**. Check whether the hidden information is a benefit on a character (**Buff**), an unknown property on gear (**Item identification**), a secret prize (**Hidden reward**) or a penalty the player may incur (**Hidden cost**). A merchant’s payment for the item is its **Resale value**. The [bond and inventory checks](../tests/bond-queries.json) exercise these distinctions.

## When a teammate wears my gear

“Give my friend the chance to parry” can mean granting a move through **Ability sharing** or changing the timing of a **Parry window**. Check whether the friend can use the move at all, then test the earliest and latest successful press. If the friend receives part of my strength while I keep mine, check **Buff sharing**. Record the **Donor**, the **Recipient** and who holds the item. [Epic on ability ownership](https://dev.epicgames.com/documentation/en-us/unreal-engine/understanding-the-unreal-engine-gameplay-ability-system) and [granting and revoking abilities](https://dev.epicgames.com/documentation/en-us/unreal-engine/using-gameplay-abilities-in-unreal-engine)

| Player request | What to check |
| --- | --- |
| Each part has its own bonus. | An **Item affix** describes an extra property. Check whether its **Stat modifier** adds a fixed amount or scales a stat by a percentage. Try two different starting values. |
| Taking it off should remove the boost. | Compare the **Equipment bonus** before equipping, while wearing and after removal. Equip it again and check that the benefit applies once. A **Set bonus** may also depend on other pieces. |
| Keep the same bonus after loading. | Save two copies with different rolls. Reload the save, swap their inventory slots and check each **Item instance** by its own ID. A stored percentage should stay the same even if the wearer’s base stat changes. |
| My shield still flashes after I reconnect. | Compare the returning player’s **Gameplay cue** with the host’s current parry window. Try a normal block too. Restore the active indicator on the correct player and check that a one-time sound stays silent. |

For a returning player, restore **Player state** before checking the cue. A late arrival needs the current effects through **Late join synchronization**. A display that disagrees with the host may need **Resynchronization**. Try the [effect and reconnect checks](../tests/effects-queries.json).

- [Epic on modifiers, active effects and cues](https://dev.epicgames.com/documentation/unreal-engine/gameplay-effects-for-the-gameplay-ability-system-in-unreal-engine) and [Xbox guidance on sensory cues](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103)
- [Unity on inventory instances](https://docs.unity.com/en-us/economy/player-data) and [Epic on saving and loading](https://dev.epicgames.com/documentation/en-us/unreal-engine/saving-and-loading-your-game-in-unreal-engine)
- [Unity on reconnecting players](https://mp-docs.dl.it.unity3d.com/netcode/current/advanced-topics/session-management/) and [ongoing state versus one-time events](https://mp-docs.dl.it.unity3d.com/netcode/current/learn/rpcvnetvar/)

## What happened during the freeze?

For “the game freezes when lots of enemies are on screen,” record whether the game recovers on its own and how long the interruption lasts. Keep the enemy count and camera position comparable between runs.

| Observation | Terms to check |
| --- | --- |
| One frame takes much longer, then movement returns to normal. | Hitching, Hitch rate |
| Movement stays slow throughout the encounter. | Frame rate, Frame drop |
| Motion looks uneven despite a steady average FPS. | Frame pacing |
| The game stays open but stops responding. | Application hang |
| The game exits unexpectedly. | Application crash |

**Frame time** measures how long a frame took. **Frame budget** gives the time available at the target rate, about 16.7 ms at 60 FPS. A 99th percentile frame time describes the slow end of the sample. Keep the worst spikes visible too, since a short hitch can fall beyond that percentile.

If taking a screenshot causes a stutter, compare runs with and without the capture to estimate **Capture overhead**. Check whether copying pixels back from the graphics device (**GPU readback**) stalls the frame. Time image encoding and file writing separately before choosing a fix. The [frame and capture checks](../tests/frame-queries.json) include both symptoms and measurements.

## Coverage and sources

These references cover the disciplines behind the entries. The definitions and example requests are original. Terms can vary by game and engine. The links are for further reading and lookup works offline.

| Topic | Examples | References |
| --- | --- | --- |
| Rules and balance | Core loop, progression, counterplay, build diversity | [GDC on gameplay loops](https://www.gdcvault.com/play/1014958/The-Turducken-Method-of-Game) · [Riot on balance](https://2xko.riotgames.com/en-gb/news/dev/2xko-live-balance-philosophy/) |
| Rewards and items | Resource sinks, item stacks, consumables | [Machinations on economies](https://machinations.io/articles/what-is-game-economy-design) · [PlayFab inventory](https://learn.microsoft.com/en-us/gaming/playfab/economy-monetization/economy-v2/inventory/items-and-inventory-overview) |
| Controls | Bindings, stick deadzone, rumble, remapping | [Epic input](https://dev.epicgames.com/documentation/en-us/unreal-engine/input-overview-in-unreal-engine) · [Microsoft XInput](https://learn.microsoft.com/en-us/windows/win32/xinput/getting-started-with-xinput) · [Gamepad controls](https://learn.microsoft.com/en-us/windows/win32/api/xinput/ns-xinput-xinput_gamepad) · [Godot events](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html) · [Xbox input guidance](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107) |
| Platforming | Acceleration, jump height, corner correction | [Maddy Makes Games on forgiveness](https://www.maddymakesgames.com/articles/celeste_and_forgiveness/) · [Platformer Toolkit](https://gmtk.itch.io/platformer-toolkit/devlog/395523/behind-the-code) |
| Companion behavior | Taming, recruitment, follow behavior and orders | [Epic on NPC types](https://dev.epicgames.com/documentation/en-us/fortnite/npc-types-in-unreal-editor-for-fortnite) · [Hiring and commands](https://dev.epicgames.com/documentation/fortnite/using-guard-spawner-devices-in-fortnite-creative) · [Microsoft on following an owner](https://learn.microsoft.com/en-us/minecraft/creator/documents/entitybehaviorcomponents) |
| Companion progression | Battle stances, cosmetic followers, summoning and training | [Square Enix on companions](https://na.finalfantasyxiv.com/a_realm_reborn/system/companions/) · [Learning skills](https://na.finalfantasyxiv.com/uiguide/faq/faq-chocobo/chocobo_skill.html) · [BioWare on summoning and roles](https://www.swtor.com/patchnotes/game-update-4-0-knights-of-the-fallen-empire-early-access/) |
| Practice | Ally trials, target dummies and firing ranges | [Blizzard on selecting an ally](https://news.blizzard.com/en-us/article/20481262/heroes-of-the-storm-patch-notes-january-24-2017) · [Testing damage on a dummy](https://news.blizzard.com/en-us/article/19893628/heroes-of-the-storm-patch-notes-october-6-2015) · [EA on range controls](https://forums.ea.com/blog/apex-legends-game-info-hub-en/revelry-patch-notes/9466007) |
| Gear | Previewing, equipping and attaching weapons | [Trying on equipment](https://na.finalfantasyxiv.com/uiguide/fashion/equipment-try/equipment_dreamfitting.html) · [Epic on inventory and equipment](https://dev.epicgames.com/documentation/en-us/unreal-engine/lyra-inventory-and-equipment-in-unreal-engine) · [Skeletal mesh sockets](https://dev.epicgames.com/documentation/en-us/unreal-engine/skeletal-mesh-sockets-in-unreal-engine) |
| Weapon handling | Hand slots, two-handed weapons, dual wielding and swapping sets | [Microsoft on equipment slots](https://learn.microsoft.com/en-us/minecraft/creator/scriptapi/minecraft/server/equipmentslot?view=minecraft-bedrock-stable) · [Two-handed weapons](https://help.elderscrollsonline.com/app/answers/detail/a_id/2603/~/can-i-equip-a-sword-at-the-same-time-as-my-bow%3F) · [Xbox on dual wielding](https://news.xbox.com/en-us/2018/07/13/10-tips-earthfall-available-now-xbox-one/?ver=3.7.1) · [Switching weapons](https://help.elderscrollsonline.com/app/answers/detail/a_id/2567/~/how-do-i-switch-weapons) |
| Attack controls | Drawing, sheathing, auto-attacks, melee attacks, taps and holds | [Square Enix controls](https://na.finalfantasyxiv.com/game_manual/operation/) · [Epic on melee attacks](https://dev.epicgames.com/documentation/fortnite/using-melee-designer-devices-in-fortnite-creative) · [Unity input interactions](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.14/manual/Interactions.html) · [Epic on repeated input](https://dev.epicgames.com/documentation/en-us/unreal-engine/API/Plugins/EnhancedInput/UInputTriggerPulse) · [Xbox accessibility guidance](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107) |
| Attack direction | Spear thrusts, sweeping strikes | [Amazon Games on thrusts](https://www.newworld.com/en-us/game/releases/december-update-winter-convergence) · [Sweep adjustments](https://www.newworld.com/en-gb/game/releases/into-the-void) · [Torn Banner on attack types](https://chivalry2.com/2022/10/04/reinforced-update-patch-notes/) |
| Image quality | Grain, motion blur, shimmering, aliasing, ghosting and sharpening | [Unity film grain](https://docs.unity3d.com/Packages/com.unity.render-pipelines.universal@14.0/manual/Post-Processing-Film-Grain.html) · [Unity motion blur](https://docs.unity3d.com/Packages/com.unity.render-pipelines.universal@14.0/manual/Post-Processing-Motion-Blur.html) · [Godot antialiasing](https://docs.godotengine.org/en/4.5/tutorials/3d/3d_antialiasing.html) · [Epic temporal reconstruction](https://dev.epicgames.com/documentation/unreal-engine/temporal-super-resolution-in-unreal-engine) · [AMD sharpening](https://gpuopen.com/fidelityfx-cas/) |
| Combat feedback | Hit sparks, hit confirms, stylized frames and effect visibility | [Infil on hit sparks](https://ki.infil.net/basics4.html) · [Hit confirms in play](https://ki.infil.net/jago.html) · [80 Level on Pierrick Picaut’s impact frames](https://80.lv/articles/learn-how-to-add-accents-to-your-animations-with-impact-frames) · [Riot on visual clarity](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) · [Adobe on pixelation](https://www.adobe.com/products/photoshop/fix-pixelated-image.html) |
| Gear changes and sales | Automatic equipping, buying and selling prices, protecting an item | [Epic on granting and equipping items](https://dev.epicgames.com/documentation/en-us/fortnite/using-item-granter-devices-in-fortnite-creative) · [RPG Maker equipment prices](https://rpgmakerofficial.com/product/MZ_help-en/01_08_05.html) · [Item locking in the official patch notes](https://forums.elderscrollsonline.com/en/discussion/272087/playstation-4-patch-notes-v1-14) |
| Timed group play | Readability, positioning, stopping movement and confirming readiness | [Xbox on viewing distance](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/101) · [Epic on UI anchors](https://dev.epicgames.com/documentation/unreal-engine/umg-anchors-in-unreal-engine-ui?lang=en-US) · [Stopping current movement](https://dev.epicgames.com/documentation/en-us/unreal-engine/BlueprintAPI/Components/Movement/StopMovementImmediately) · [Ignoring movement input](https://dev.epicgames.com/documentation/unreal-engine/BlueprintAPI/Input/SetIgnoreMoveInput) · [Square Enix on ready checks](https://na.finalfantasyxiv.com/game_manual/pp/) |
| Ground items | Pickup cues, light beams, edge arrows and item names | [Epic on item spawners](https://dev.epicgames.com/documentation/en-us/fortnite/using-item-spawner-devices-in-fortnite-creative) · [Epic on beacons and arrows](https://dev.epicgames.com/documentation/fortnite/using-beacon-devices-in-fortnite-creative?lang=en-US) · [Item labels in patch notes](https://forum.lastepoch.com/t/beta-0-8-2-patch-notes/37724) |
| Object use | Working interactions and misleading visual cues | [Epic on interactable components](https://dev.epicgames.com/documentation/en-us/fortnite/interactable-components) · [Game Developer on false affordances](https://www.gamedeveloper.com/design/affordance-design-in-half-life-2) |
| Player visibility | Separation, identity and party status | [Craig Reynolds on separation](https://www.red3d.com/cwr/steer/gdc99/) · [Epic on player markers](https://dev.epicgames.com/documentation/en-us/fortnite/using-player-marker-devices-in-fortnite-creative) · [Square Enix on the party list](https://na.finalfantasyxiv.com/game_manual/view/) · [Xbox on multiple cues](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103) |
| Team resources | Transfers between players and shared meters | [Blizzard on sharing resources](https://news.blizzard.com/en-us/article/4552959/game-guide-team-strategies) · [Xbox Wire on spending from a shared pool](https://news.xbox.com/en-us/2026/06/09/star-wars-zero-company-tactics-interview/) |
| Ally links | Tethers, borrowing abilities and bond progression | [Valve on tethering](https://www.dota2.com/hero/io?l=english) · [Xbox Wire on borrowing abilities](https://news.xbox.com/en-us/2021/06/17/the-design-behind-scarlet-nexus/) · [Bond levels and bonuses](https://news.xbox.com/en-us/2021/06/25/8-tips-scarlet-nexus/) |
| Revealing hidden information | Invisible targets and unknown item properties | [Valve on true sight](https://www.dota2.com/700/gameplay/) · [Stealth and detection](https://wiki.leagueoflegends.com/en-us/Stealth) · [Identifying an item](https://wiki.guildwars.com/wiki/Identification) |
| Exchanges | Gifts, item transfers, donors and agreement on an offer | [Epic on accepting or declining gifts](https://www.epicgames.com/help/c-32735058/c-36403860/a14382156) · [PlayFab inventory transfers](https://learn.microsoft.com/en-us/xbox/playfab/economy-monetization/economy-v2/inventory/#transfer-inventory-items) · [Digital Extremes on donor items](https://www.warframe.com/uk/patch-notes/switch/26-0-8) · [Steam trade offers](https://help.steampowered.com/en/faqs/view/1115-91C5-050C-1D60) |
| Local controls | Device pairing, split keyboards and per-player menus | [Unity player input](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.10/manual/PlayerInput.html) · [Unity multiplayer interfaces](https://docs.unity3d.com/Packages/com.unity.inputsystem@1.10/manual/UISupport.html#multiplayer-uis) · [Epic on input routing](https://dev.epicgames.com/documentation/en-us/unreal-engine/commonui-input-technical-guide-for-unreal-engine) |
| Combat benefits | Shared buffs, activation conditions, parry timing and hidden prizes | [Riot on buff sharing](https://www.leagueoflegends.com/en-sg/news/game-updates/patch-13-11-notes/) · [Epic on gameplay abilities](https://dev.epicgames.com/documentation/unreal-engine/understanding-the-unreal-engine-gameplay-ability-system) · [Ubisoft on parry windows](https://www.ubisoft.com/en-us/game/for-honor/news-updates/3Z6Zf6NmR8yaEU7h0gY5V9/patch-notes-2501) · [A hidden reward example](https://news.ubisoft.com/en-gb/article/20x1vIjVZwX7f14yN12JaV/the-division-2-broken-rain-incursion-everything-you-need-to-know) |
| Interruptions | Hitches, hangs and crashes | [Epic on measuring hitch rate](https://dev.epicgames.com/documentation/en-us/fortnite/technical-performance-in-fortnite) · [Apple on responsiveness](https://developer.apple.com/documentation/xcode/understanding-user-interface-responsiveness/) · [Apple on crash reports](https://developer.apple.com/documentation/xcode/analyzing-a-crash-report) |
| Capture costs | Profiling overhead and pixel transfers | [Microsoft PIX timing captures](https://learn.microsoft.com/en-us/windows/pix/timing-captures/timing-captures-overview) · [Unity on pixel readback](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Texture2D.ReadPixels.html) · [Unity on asynchronous screenshot capture](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/ScreenCapture.CaptureScreenshotIntoRenderTexture.html) |
| Combat timing | Frame advantage, anti-air, hit confirms, pressure | [Infil on attacking](https://ki.infil.net/basics2.html) · [Riot on move timing](https://2xko.riotgames.com/en-us/news/game-updates/2xko-patch-notes-1-1-5/) |
| Abilities and shooting | Status effects, hitscan, projectiles, spread | [Epic gameplay effects](https://dev.epicgames.com/documentation/en-us/unreal-engine/gameplay-effects-for-the-gameplay-ability-system-in-unreal-engine) · [Epic shooter sample](https://dev.epicgames.com/documentation/en-us/unreal-engine/shooter-game?application_version=4.27) · [Riot on spread](https://playvalorant.com/en-us/news/game-updates/valorant-patch-notes-6-11/) |
| Movement and physics | Walkable slopes, impulses, joints, tunneling | [Unity character controller](https://docs.unity3d.com/6000.0/Documentation/Manual/class-CharacterController.html) · [Unity bounding boxes](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Bounds.html) · [Box2D simulation](https://box2d.org/documentation/md_simulation.html) |
| Enemy decisions | Behavior trees, perception, path cost, flanking | [Epic behavior trees](https://dev.epicgames.com/documentation/unreal-engine/behavior-trees-in-unreal-engine) · [Epic perception](https://dev.epicgames.com/documentation/en-us/unreal-engine/ai-perception-in-unreal-engine) · [Epic navigation](https://dev.epicgames.com/documentation/en-us/unreal-engine/navigation-system-in-unreal-engine) · [Game AI Pro on utility](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf#page=1) |
| Camera | Follow behavior, field of view, camera obstruction | [Godot Camera2D](https://docs.godotengine.org/en/stable/classes/class_camera2d.html) · [Unity cameras](https://docs.unity3d.com/6000.0/Documentation/Manual/class-Camera.html) · [Epic camera booms](https://dev.epicgames.com/documentation/en-us/unreal-engine/camera-components?application_version=4.27) |
| Level design | Blockout, traversal, orientation, pacing | [The Level Design Book on blockouts](https://book.leveldesignbook.com/process/blockout) · [Wayfinding](https://book.leveldesignbook.com/process/blockout/wayfinding) · [Pacing](https://book.leveldesignbook.com/process/preproduction/pacing) |
| Story and dialogue | Branching dialogue, choices, story flags | [Inkle writing guide](https://github.com/inkle/ink/blob/master/Documentation/WritingWithInk.md) |
| Character art | Topology, UVs, skin weights, swappable parts | [Unity mesh data](https://docs.unity3d.com/6000.0/Documentation/Manual/mesh-vertex-data.html) · [Maya retopology](https://help.autodesk.com/cloudhelp/2023/ENU/Maya-Modeling/files/GUID-8B176ACA-FBEA-4756-B55E-130AD3E75BA9.htm) · [Skin weights](https://help.autodesk.com/cloudhelp/2025/ENU/Maya-CharacterAnimation/files/GUID-7D773C38-F9CF-4141-8ADD-4E0454838BB7.htm) · [Epic modular characters](https://dev.epicgames.com/documentation/unreal-engine/working-with-modular-characters-in-unreal-engine) |
| Animation | Anticipation, blending, pose selection, planted feet | [Animation Mentor](https://www.animationmentor.com/blog/tutorial-12-principles-of-animation/) · [Epic retargeting](https://dev.epicgames.com/documentation/en-us/unreal-engine/ik-rig-animation-retargeting-in-unreal-engine) · [Motion warping](https://dev.epicgames.com/documentation/en-us/unreal-engine/motion-warping-in-unreal-engine) · [Animation events](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-notifies-in-unreal-engine) |
| Surfaces and lighting | Roughness, normals, material maps, indirect light | [Epic material inputs](https://dev.epicgames.com/documentation/en-us/unreal-engine/material-inputs-in-unreal-engine) · [Epic lighting](https://dev.epicgames.com/documentation/en-us/unreal-engine/lighting-the-environment-in-unreal-engine) · [Unity mipmaps](https://docs.unity3d.com/6000.0/Documentation/Manual/texture-mipmaps-introduction.html) |
| Rendering | Color grading, exposure, bloom, anti-aliasing | [Epic post-processing](https://dev.epicgames.com/documentation/en-us/unreal-engine/post-process-effects-in-unreal-engine) · [Anti-aliasing and upscaling](https://dev.epicgames.com/documentation/en-us/unreal-engine/anti-aliasing-and-upscaling-in-unreal-engine) |
| Visual effects and 2D | Particle bursts, trails, tiles, decals | [Unity particles](https://docs.unity3d.com/6000.0/Documentation/Manual/ParticleSystemModules.html) · [Unity trails](https://docs.unity3d.com/6000.0/Documentation/Manual/class-TrailRenderer.html) · [Godot tiles](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilesets.html) · [Epic decals](https://dev.epicgames.com/documentation/en-us/unreal-engine/decal-materials-in-unreal-engine) |
| Sound | Direction, attenuation, occlusion, mixer groups | [Epic spatial audio](https://dev.epicgames.com/documentation/unreal-engine/spatialization-overview-in-unreal-engine) · [FMOD mixing](https://www.fmod.com/docs/studio/mixing.html) · [Epic voice limits](https://dev.epicgames.com/documentation/en-us/unreal-engine/sound-concurrency-reference-guide) |
| Music | Stems, musical transitions, adaptive scoring | [Splice on interactive music](https://splice.com/blog/interactive-music-system-video-games/) · [Epic adaptive soundtrack](https://dev.epicgames.com/documentation/fortnite/yacht-heist-1-the-patchwork-adaptive-soundtrack-in-fortnite-creative) |
| UI and accessibility | Captions, menu narration, color cues, motion settings | [Xbox cues](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103) · [Captions](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/104) · [Narration](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/106) · [Motion](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/117) |
| Online play | Lobbies, matchmaking, authority, latency, rollback | [PlayFab matchmaking](https://learn.microsoft.com/en-us/gaming/playfab/multiplayer/matchmaking/how-matchmaking-works) · [Epic networking](https://dev.epicgames.com/documentation/en-us/unreal-engine/networking-overview-for-unreal-engine) · [Riot netcode](https://www.riotgames.com/en/news/peeking-valorants-netcode) · [GGPO rollback](https://www.ggpo.net/) |
| State synchronization | Prediction, reconciliation, snapshots, lockstep | [Gabriel Gambetta on reconciliation](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [Glenn Fiedler on snapshots](https://gafferongames.com/post/snapshot_interpolation/) · [Lockstep](https://gafferongames.com/post/deterministic_lockstep/) |
| Persistence | Save slots, game state, synchronization | [Epic saving and loading](https://dev.epicgames.com/documentation/en-us/unreal-engine/saving-and-loading-your-game-in-unreal-engine) · [Steam Cloud](https://partner.steamgames.com/doc/features/cloud?l=english) |
| Performance | Frame time, draw calls, culling, detail levels | [Epic profiling](https://dev.epicgames.com/documentation/unreal-engine/introduction-to-performance-profiling-and-configuration-in-unreal-engine) · [Unity draw calls](https://docs.unity3d.com/6000.0/Documentation/Manual/optimizing-draw-calls-choose-method.html) · [Occlusion culling](https://docs.unity3d.com/6000.0/Documentation/Manual/OcclusionCulling.html) · [Mesh LOD](https://docs.unity3d.com/6000.0/Documentation/Manual/LevelOfDetail.html) |
| Production | Development builds, packaging, gameplay testing | [Epic packaging](https://dev.epicgames.com/documentation/unreal-engine/packaging-your-project?lang=en-US) · [Epic automation](https://dev.epicgames.com/documentation/en-us/unreal-engine/automation-test-framework-in-unreal-engine) · [Multiplayer tests](https://dev.epicgames.com/documentation/en-us/unreal-engine/testing-multiplayer-in-unreal-engine) |
| Modes and genres | Action RPGs, strategy, team objectives | [PlayStation gaming glossary](https://www.playstation.com/en-us/editorial/playstation-ultimate-gaming-glossary/) · [Xbox on RTS](https://news.xbox.com/en-us/2015/08/07/games-know-your-genre-rts/) · [Epic capture the flag](https://dev.epicgames.com/documentation/fortnite/build-a-capture-the-flag-in-unreal-editor-for-fortnite?lang=en-US) |
| Virtual reality | Room-scale tracking, teleportation, motion controls | [Godot locomotion](https://docs.godotengine.org/en/4.4/tutorials/xr/basic_xr_locomotion.html) · [Room scale](https://docs.godotengine.org/en/4.4/tutorials/xr/xr_room_scale.html) · [Microsoft motion controllers](https://learn.microsoft.com/en-us/windows/mixed-reality/design/motion-controllers) |
| Playthroughs | Game capture, run, walkthrough, boss encounter | [OBS game capture](https://obsproject.com/kb/game-capture-source) · [Epic gameplay recording](https://dev.epicgames.com/documentation/unreal-engine/record-gameplay-in-unreal-engine) · [Steam gameplay footage](https://partner.steamgames.com/doc/store/trailer?l=english) |
| Shops and loot | Vendors, stock, purchases and item grants | [Unity virtual purchases](https://docs.unity.com/en-us/economy/add-virtual-purchase) · [Epic vending machines](https://dev.epicgames.com/documentation/en-us/fortnite/using-vending-machine-devices-in-fortnite-creative) |

## Check a phrase

Each case under [games](../tests/game-queries.json), [playthroughs](../tests/playthrough-queries.json) and [player feedback](../tests/feedback-queries.json) pairs a plain-language `query` with the expected `term` in the first three results. When adding a term, try the full name, an everyday description and a nearby concept that could be confused with it. Keep numbers and tuning choices in examples separate from any requirements the player actually gave.
