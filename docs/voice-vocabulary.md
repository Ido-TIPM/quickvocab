# When a sound disappears

Try one short description from the [example questions](../tests/voice-queries.json). A missing sound has several possible causes. Replay one hit, then trigger a second hit before the first one finishes. Watch the active sounds and listen once with the music muted.

| What changes | Term to try | How to check |
| --- | --- | --- |
| The first clang stops as the next begins. | **Voice stealing** | Check whether a full group replaced an active voice. A single reused playback source can also interrupt itself. |
| Both clangs play, or only one player gets a sound. | **Sound concurrency** | Count active instances. Compare one shared limit with a separate limit per actor. **Audio priority** can affect which voices survive. |
| The second hit never starts. | **Retrigger time** | Try the same sound just inside and outside the minimum interval. Check the concurrency rule for rejecting new voices too. |
| A replacement clicks. | **Voice steal release time** | Vary the fade applied to the outgoing sound and listen to the handoff. |
| A playing warning disappears under music. | **Audio masking** | Compare the isolated cue with the full **audio mix**. Try **ducking** if other channels should dip automatically during a warning. |
| The effect is faint even in isolation. | **Audibility** | Inspect its effective level, listener distance and routing. A virtual voice may retain its place without being mixed. |
| The hit sounds late. | **Audio latency** | Compare contact, scheduled playback and speaker output. If only the recording is wrong, check **audio sync** and whether the gap grows over time. |

See [Unreal’s playback limits and resolution rules](https://dev.epicgames.com/documentation/unreal-engine/sound-concurrency-reference-guide), [Unity’s audio profiler](https://docs.unity3d.com/6000.0/Documentation/Manual/ProfilerAudio.html), [frequency masking](https://izotope.com/community/blog/what-is-frequency-masking) and [mixer ducking](https://docs.unity3d.com/6000.0/Documentation/Manual/AudioMixerInspectors.html). [Android’s timing definitions](https://developer.android.com/ndk/guides/audio/audio-latency) distinguish device output from earlier processing. A slow cue can also start in the game logic. Check whether the player can [recognize the event with sound off](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/103).

## What can each player see?

A tree hiding a character is **occlusion**. Moving the camera to restore the view is **camera deocclusion**. Making the tree temporarily transparent is **occluder fading**. Test a solid trunk, a doorway and an overhead label separately. A HUD label belongs to **HUD occlusion**. Compare [camera repositioning](https://docs.unity3d.com/Packages/com.unity.cinemachine@3.1/manual/CinemachineDeoccluder.html) with [obstruction transparency](https://dev.epicgames.com/documentation/en-us/fortnite/using-fixed-angle-camera-devices-in-fortnite-creative).

Equip a helmet, keep a spare one in the bag and connect a second player. Check the character model, then the data received by the second client.

- **Equipment visualization** puts the worn helmet on the head. **Equipment replication** lets another player see it change. Check a late joiner too.
- **Personal inventory** means each player has a separate collection. **Owner-only replication** controls who receives selected state. Hiding a menu alone cannot establish what other clients received.

See [the inventory and equipment comparison](https://dev.epicgames.com/documentation/en-us/unreal-engine/lyra-inventory-and-equipment-in-unreal-engine), [replication conditions](https://dev.epicgames.com/documentation/en-us/unreal-engine/replicate-actor-properties-in-unreal-engine) and [modular character parts](https://dev.epicgames.com/documentation/en-us/unreal-engine/working-with-modular-characters-in-unreal-engine). For a companion that makes space when surrounded, the protective role is **peel**. A shove is **knockback**. The [game guide](game-vocabulary.md) compares ways a companion can protect an ally.

## Web visibility and state

| Request | Term and check |
| --- | --- |
| Pause work in a background tab. | Use the [Page Visibility API](https://developer.mozilla.org/en-US/docs/Web/API/Page_Visibility_API). To detect a particular item scrolling into view, use [IntersectionObserver](https://developer.mozilla.org/en-US/docs/Web/API/Intersection_Observer_API). |
| Hide the button but leave room for it. | Compare [CSS visibility](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/visibility) with [`display: none`](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/display), which removes the box from layout. Check focus behavior too. |
| Only show the checkout button when there are items. | Use [conditional rendering](https://react.dev/learn/conditional-rendering). Switching between views can preserve or reset component state depending on identity. |
| Remember an unfinished draft, but clear it for a new recipient. | Test [state preservation and state reset](https://react.dev/learn/preserving-and-resetting-state) by switching away and back. For two panels editing one value, consider [lifting state](https://react.dev/learn/sharing-state-between-components). |
| A timer sees an old count. | Check for a [stale closure](https://react.dev/reference/eslint-plugin-react-hooks/lints/exhaustive-deps). For multiple queued increments that must build on pending state, use an [updater function](https://react.dev/learn/queueing-a-series-of-state-updates). |

## Busy services

Compare a job alone and with a competing job to identify [resource contention](https://learn.microsoft.com/en-us/azure/architecture/best-practices/background-jobs). If one tenant's workload slows others, investigate a [noisy neighbor](https://learn.microsoft.com/en-us/azure/architecture/antipatterns/noisy-neighbor/noisy-neighbor). Measure which resource is unavailable.

- [Connection pool exhaustion](https://docs.sqlalchemy.org/en/20/errors.html) can leave requests waiting for a database connection.
- [Thread pool starvation](https://learn.microsoft.com/en-us/dotnet/core/diagnostics/debug-threadpool-starvation) can delay work despite low CPU usage.
- [Head-of-line blocking](https://aws.amazon.com/blogs/compute/introducing-queue-consumption-mode-for-apache-kafka-in-aws-lambda/) occurs when independent work must wait for an earlier item because of ordering.

## Model timing and evaluation

Mark the request, first generated token and last generated token. **Time to first token** measures the initial wait. **Inter-token latency** describes gaps during generation. **End-to-end latency** includes the initial wait and the rest of the response. Report **output token throughput** separately for a single request or all concurrent requests over a stated interval. Words and streamed chunks can each contain several tokens. See [NVIDIA’s metric definitions](https://docs.nvidia.com/nim/benchmarking/llm/latest/metrics.html).

Compare two versions on the same [evaluation dataset](https://developers.openai.com/api/docs/guides/evaluation-best-practices/) using a [scoring rubric](https://www.anthropic.com/research/demystifying-evals-for-ai-agents). Test questions or close variants in training can cause [benchmark contamination](https://aclanthology.org/2023.findings-emnlp.722/). Fitting a scaler on held-out rows is another form of [data leakage](https://scikit-learn.org/stable/common_pitfalls.html). Use a [grouped split](https://scikit-learn.org/stable/modules/cross_validation.html) to keep related samples from crossing the training and evaluation boundary.

## When a wallet says “1 coins”

Use **pluralization** to choose the word form for the current amount. Check 0, 1 and 2 coins as you buy and sell. Keep the count and noun together in the translated message so translators can reorder them. Other languages may need more test cases. See [Unicode plural rules](https://cldr.unicode.org/index/cldr-spec/plural-rules) and [Unreal text localization](https://dev.epicgames.com/documentation/en-us/unreal-engine/text-localization-in-unreal-engine).
