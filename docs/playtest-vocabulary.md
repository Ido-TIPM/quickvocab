# Turning a playtest request into checks

Use one lookup per action. Keep the player's words, numbers and stopping point. A suggestion names part of the request. It does not decide the rules of the game.

## A recording request

> Show me the whole run from choosing a character until you beat the first boss. One take, game sound only.

| Look up | Term | What to check |
| --- | --- | --- |
| play it straight through | Playthrough | The video begins at character selection and shows the choices along the way. |
| one take | Uncut footage | The recording includes menus, loading and the entire fight in sequence. |
| after the first boss | Boss encounter | The viewer sees the win. The next encounter stays outside the recording. |
| game audio only | Application audio capture | Play back the file. Listen for the game and check that the microphone, other apps and notifications are absent. |

A game can mix team chat into the same output as its sound effects. When the request excludes chat, check **Voice chat** and **Audio routing** too. Selecting the game window determines what the viewer sees. Check the sound sources separately.

**Playback speed** describes how fast the video plays. **Time scale** describes how fast the simulation runs. Keep them separate when checking a complaint about slow combat. An engine **Replay** can store game events or state. For a video someone can watch outside the game, look up **Gameplay capture**.

## Similar requests with different checks

| What the player says | Term | Check |
| --- | --- | --- |
| Holding attack should keep me swinging. | Hold to repeat | Hold through several legal attacks, then release and watch for an extra swing. |
| Tapping over and over hurts. Just let me tap once. | Single-press alternative | Complete the action with one press and release. |
| Give me longer to react to this prompt. | Response window | Try the same input early, near the new deadline and after it expires. |
| Give me more time to pick an upgrade. | Adjustable time limit | Change the timer and confirm that the choice stays available for the selected duration. |
| Let me solve the puzzle without a clock. | Untimed mode | Wait past the old deadline. Confirm that the puzzle still accepts a solution. |
| Who can grab this drop? | Loot ownership | Check each player's pickup permission and what both screens show once it is claimed. |
| Everyone should get their own drop. | Personal loot | Collect one player's item and confirm that the other player's reward remains available. |
| We should take turns picking one prize. | Loot draft | Verify the turn order, the pick limit and what happens to claimed items. |
| My partner left and I want to continue alone. | Drop-out co-op | Have the other player leave. Check the remaining player's progress and controls. |
| The host left. Keep the party playing. | Host migration | Confirm who takes over, then compare the map, inventory and current objective for everyone. |

For a player returning after a disconnect, check **Rejoin**. For a new teammate arriving mid-match, check **Late join synchronization**. Open a chest before the connection changes and compare its contents and each inventory afterward.

## Guides by topic

- Recording scope and review are covered by [OBS game capture](https://obsproject.com/kb/game-capture-source), [window capture](https://obsproject.com/kb/window-capture-sources), [display capture](https://obsproject.com/kb/display-capture-sources), [console recording](https://www.playstation.com/en-us/support/games/capture-ps5-gameplay-screenshots/), [Steam timeline events](https://partner.steamgames.com/doc/features/timeline) and [Epic replays](https://dev.epicgames.com/documentation/en-us/unreal-engine/using-the-replay-system-in-unreal-engine).
- For sound, see [OBS application audio](https://obsproject.com/kb/application-audio-capture-guide/), [multiple tracks](https://obsproject.com/kb/multiple-audio-track-recording-guide), [Epic submixes](https://dev.epicgames.com/documentation/en-us/unreal-engine/overview-of-submixes-in-unreal-engine), [voice chat](https://dev.epicgames.com/documentation/unreal-engine/voice-chat-interface-in-unreal-engine) and [Unity push-to-talk](https://docs.unity.com/en-us/vivox-unreal/developer-guide/transmission/push-to-talk).
- For export and timing, see [digital audio basics](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Audio_concepts), [OBS audio and video formats](https://obsproject.com/kb/audio-video-formats-guide/), [hardware encoding](https://obsproject.com/kb/hardware-encoding) and [FFmpeg stream copying and transcoding](https://ffmpeg.org/ffmpeg.html).
- For accessible controls, see [Xbox input](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), [alternatives to rapid input](https://gameaccessibilityguidelines.com/avoid-repeated-inputs-button-mashing-quick-time-events/), [key repeat timing](https://support.apple.com/guide/mac-help/mchl0311bdb4/mac) and [Windows keyboard filters](https://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-filterkeys).
- The [Xbox time limits guide](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/116) addresses non-gameplay interactions. For gameplay timing, see [Xbox difficulty](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/108) and [alternatives to precise timing](https://gameaccessibilityguidelines.com/do-not-make-precise-timing-essential-to-gameplay-offer-alternatives-actions-that-can-be-carried-out-while-paused-or-a-skip-mechanism/).
- For inventory and trading, see [Unity item instances](https://docs.unity.com/en-us/economy/player-data), [PlayFab inventory operations](https://learn.microsoft.com/en-us/gaming/playfab/economy-monetization/economy-v2/inventory/items-and-inventory-overview), [binding on pickup](https://help.bethesda.net/app/answers/detail/a_id/26815/~/why-was-my-item-bound-to-my-character-even-though-they-never-wore-it%3F) and [item exchanges](https://help.bethesda.net/app/answers/detail/a_id/6116/~/what-options-are-available-to-trade-items-between-players%3F).
- For co-op, see [Unity session entry](https://docs.unity.com/en-us/mps-sdk/join-session), [player events](https://docs.unity.com/en-us/mps-sdk/session-player-events), [reconnection](https://mp-docs.dl.it.unity3d.com/netcode/current/advanced-topics/reconnecting-mid-game/), [PlayFab lobby ownership changes](https://learn.microsoft.com/en-us/xbox/playfab/multiplayer/lobby/ownership-changes), [Epic match state](https://dev.epicgames.com/documentation/en-us/unreal-engine/game-mode-and-game-state-in-unreal-engine) and [travel between maps](https://dev.epicgames.com/documentation/en-us/unreal-engine/travelling-in-multiplayer-in-unreal-engine).

The [playtest queries](../tests/playtest-queries.json) exercise the [shared glossary](../glossary/concepts.json). Every expected term should appear in the first three suggestions. The glossary works offline.
