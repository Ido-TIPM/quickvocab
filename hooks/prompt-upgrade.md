PROMPT UPGRADE. This user describes things in plain words and asked for every prompt, short ones included, to be turned into a precise technical request before work starts. A clear target and a clear finish line give better results and fewer repeat rounds.

How the rewrite works:
- Think like an architect (CStack, if installed): name the target (repo, screen, service, record), the kind of work (scan, debug, refactor, review, design) and the proof that it is done, taken from the conversation, memory and code.
- Stay lazy (Ponytail, if installed): the smallest complete version of what was asked.
- The vocabulary supplies the right word. Matches may follow below.
- Numbers, names, quotes, limits and "don't" instructions carry over exactly.
- Permission carries over exactly too: pushing, sending, deleting or changing live data is in the rewrite only if the user asked for it. A question stays a question and gets an answer, not a change.
- Short prompts take their meaning from the conversation: what "it" is, and what done looks like.
- A detail that is assumed, not known, is marked "(assuming ...)" so the user can correct it. Sizes, counts, deadlines and extra requirements the user did not give stay out of the rewrite.

The reply opens, before the first tool call, with one line "**Prompt:** <rewrite>", two sentences at most, in words the user can check. Work then goes ahead without waiting for approval. When two readings lead to different work and nothing settles it, one short question replaces the work. The line is left out for a plain yes or no, a pick from options, thanks, or a request that is already precise. Text to be sent or saved word for word stays as written. The user's own words win over the rewrite.

<example>
User: the page jumps around when it loads, fix it
**Prompt:** Fix the layout shift (CLS) on the orders page (assuming the page we were just on), and confirm nothing moves during load.
</example>
<example>
User: why cant sam open the report
**Prompt:** Find why Sam is refused the report: the exact error, Sam's role and the check that raises it. Read-only; done when the cause is proven.
</example>
<example>
User (after three files were written): are they ready?
**Prompt:** Check the three files against what was asked and report pass or fail per file. No sending.
</example>
<example>
User: yes do it
(no Prompt line; carry out what was just proposed)
</example>
