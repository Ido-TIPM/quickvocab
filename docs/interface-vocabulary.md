# Finding interface terms

Open typed lookup with Ctrl+Option+L on macOS or Ctrl+Alt+L on Windows. Describe what you see, where it appears and what changes when you act. If several answers fit, try a more specific phrase. The glossary matches words and aliases locally.

For example, a row of three dots can mean two things. Try **three dots menu** for hidden actions and **cut off text** for a shortened title. For a form, compare **field label**, **placeholder** and **helper text**. The label identifies the field. A placeholder disappears as you type. Helper text can keep the instructions visible.

## What to ask

| Topic | Try asking | Further reading |
| --- | --- | --- |
| Controls and feedback | What are the grey boxes that appear before the content loads? | [WAI control patterns](https://www.w3.org/WAI/ARIA/apg/patterns/), [GOV.UK components](https://design-system.service.gov.uk/components/), [Android components](https://developer.android.com/develop/ui/compose/components) |
| Windows and panels | Where can I drag an app window by its title? | [Apple window controls](https://support.apple.com/guide/mac-help/work-with-app-windows-mchlp2469/mac), [Microsoft controls](https://learn.microsoft.com/en-us/windows/apps/design/controls/) |
| Navigation and research | What is the study where users group topics into categories? | [Information architecture and navigation](https://www.nngroup.com/articles/ia-vs-navigation/), [card sorting](https://www.nngroup.com/articles/card-sorting-definition/), [Deceptive Patterns](https://www.deceptive.design/types), [GOV.UK usability testing](https://www.gov.uk/service-manual/user-research/using-moderated-usability-testing) |
| Keyboard and accessibility | Why am I stuck inside the editor and unable to tab out? | [WCAG 2.2](https://www.w3.org/TR/WCAG22/), [keyboard interaction](https://www.w3.org/WAI/ARIA/apg/practices/keyboard-interface/), [accessible names](https://www.w3.org/WAI/ARIA/apg/practices/names-and-descriptions/) |
| Design systems and color | What is the shared value I change once to update spacing everywhere? | [USWDS design tokens](https://designsystem.digital.gov/design-tokens/), [CSS Color](https://www.w3.org/TR/css-color-4/) |
| Type and legibility | How do I spread all the letters in a heading farther apart? | [Adobe on kerning and tracking](https://helpx.adobe.com/indesign/using/kerning-tracking.html), [USWDS typography](https://designsystem.digital.gov/components/typography/), [CSS Text](https://www.w3.org/TR/css-text-3/) |
| Responsive layout | What do you call the width where the layout switches to one column? | [CSS layout](https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/CSS_layout), [container queries](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Containment/Container_queries), [responsive images](https://developer.mozilla.org/en-US/docs/Web/HTML/Guides/Responsive_images) |
| Browser interaction | What is it called when clicking a child also triggers the parent? | [HTML forms](https://html.spec.whatwg.org/multipage/forms.html), [DOM events](https://dom.spec.whatwg.org/#events), [pointer events](https://www.w3.org/TR/pointerevents3/), [event bubbling](https://developer.mozilla.org/en-US/docs/Learn_web_development/Core/Scripting/Event_bubbling) |
| Storage and offline use | How can I keep a form after refresh but only in this tab? | [Web Storage](https://developer.mozilla.org/en-US/docs/Web/API/Web_Storage_API), [IndexedDB](https://developer.mozilla.org/en-US/docs/Web/API/IndexedDB_API), [service workers](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API) |
| State and performance | What shows my like immediately before the server confirms it? | [React optimistic updates](https://react.dev/reference/react/useOptimistic), [rendering on the web](https://web.dev/articles/rendering-on-the-web), [Web Vitals](https://web.dev/articles/vitals) |

## Scope

The [typed glossary](../glossary/concepts.json) includes controls, design language and implementation terms. Separate [hover mappings](../glossary/terms.json) depend on what the app exposes. A typed match for an effect such as a layout shift does not imply that hovering can detect its cause.

The [sample questions](../tests/interface-queries.json) pair each query with a term expected in the first three results. They cover common descriptions and close distinctions such as keeping focus in a modal while it is open versus leaving a keyboard user stuck.
