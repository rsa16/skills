---
name: wayfinder
description: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on your issue tracker, and resolve them one at a time until the way to the destination is clear.
disable-model-invocation: true
---

A loose idea arrives, too big for one session, wrapped in fog: the way to the **destination** isn't visible. This skill charts a **shared map** on the issue tracker, then resolves its **decision tickets** (questions whose answer is a decision, not a build slice) one at a time until the route is clear. Name the destination first; it shapes every ticket and fixes scope.

## Track the work

Track the phases with your harness's todo tool; a todo is not evidence.

## Plan, don't do

Wayfinder is **planning** by default: each ticket resolves a decision, and the map is done when nothing is left to decide. Only an effort's **Notes** can carry execution into the map; absent that, produce decisions, not deliverables.

## Refer by name

Every map and ticket is an issue whose **name** is its title. Refer to it by name, never by a bare id, number, or slug; `#42, #43, #44` is illegible. The id and URL ride inside the name as its link, never in place of it.

## The Map

The map is a single issue labelled `wayfinder:map`, its tickets child issues. It is an **index**, not a store: a decision lives in its ticket, so the map links it, never restates it.

**Maps and tickets are visible to collaborators.** Treat every map body, ticket body, resolution comment, and linked asset as readable by everyone with tracker access. Do not put secrets, credentials, tokens, connection strings, customer identifiers, or personal data in them. If a decision depends on a secret, cite only where it lives, such as a secret manager entry or an environment variable, and write `[redacted: kind]` where the value would go; never paste the value itself.

**Where the map, tickets, blocking, and frontier queries live is tracker-specific.** Consult the tracker doc's "Wayfinding operations" section for how this repo expresses them. If no tracker was provided, tell the user to run `/setup-skills` and default to the local-markdown tracker until one exists.

The map and ticket body shapes are in [map-shapes.md](references/map-shapes.md); load it when creating either.

### Budget and risks

Agree the **Budget** with the human while charting: a timebox, a ticket cap, or both. Check it each session. When spent, stop charting even with fog left and take the map back: accept it, redraw the destination, or grant a new budget. It bounds charting, not resolution.

Keep a **risk register**: each entry names a decision or assumption that could invalidate the destination, what it would invalidate, how you'd notice, and the ticket that settles it. A risk is not a ticket: a ticket is a question on the route, a risk is an exposure to its end. Review it each resolution; if a risk invalidates the destination, stop and redraw with the human.

### Tickets

Each ticket is a **child issue** whose body is the question, sized to one 100K token session, in the `map-shapes.md` shape.

Each carries one `wayfinder:<type>` label: `research`, `prototype`, `grilling`, or `task`. These are the only labels a map and its tickets carry, never a triage label like `ready-for-agent`: they are decisions, not implementation work. Types are in [ticket-types.md](references/ticket-types.md); load it when creating or resolving a ticket.

A session **claims** a ticket by assigning it to the dev driving the map **first**, before any work, so concurrent sessions skip it. An open, unassigned ticket is unclaimed.

Blocking uses the tracker's **native** dependency relationship, so the UI renders the frontier visually; a tracker without native blocking uses a body convention. A ticket is **unblocked** when every ticket blocking it is closed; the **frontier** is the open, unblocked, unclaimed children.

The answer is recorded on resolution, not in the body; assets are linked, not pasted.

## Fog of war

Don't chart what you can't see. **Fog of war** is the decisions you can tell are coming but can't yet pin down; resolving a ticket graduates whatever is now specifiable into fresh tickets. Write it in **Not yet specified**: in scope, just not sharp enough to ticket. Ticket when the question is sharp, even if blocked; leave it in fog when you can't phrase it; don't pre-slice fog.

## Out of scope

Work beyond the destination is **out of scope**: not fog, never in **Not yet specified**. It gets its own **Out of scope** section and never graduates; it returns only if the destination is redrawn, as a fresh effort. If an existing ticket sits past the destination, **close it** and leave one line: gist, reason, link. It stays out of **Decisions so far**.

## Approval before publishing

No map or ticket is published without a human's explicit yes. Before creating either, present a charting proposal and wait:

- **Destination**: the lines opening the map.
- **Tickets**: title, `wayfinder:<type>`, question.
- **Out of scope**: each ruling and reason.
- **Fog**: in scope, not yet sharp enough.
- **Budget**: timebox, cap, or both.
- **Risks**: what could invalidate the destination.

Approval covers the route as drawn, not later decisions. If destination or scope changes, revise and present again; if unanswered, stop.

## Invocation

Two modes. Either way, **never resolve more than one ticket per session**, with the exception of research tickets.

### Chart the map

User invokes with a loose idea.

1. **Name the destination.** Call the Skill tool twice, for "grilling" and "domain-modeling", to pin it down; it fixes scope.
2. **Map the frontier.** Grill again **breadth-first**: open decisions, steps takeable now, what falls outside. **If this surfaces no fog** (the way is clear, one session), you don't need a map; stop and ask.
3. **Agree the budget.** Propose a timebox, ticket cap, or both; the human sets the limit.
4. **Get approval.** Present the proposal; re-present on any change.
5. **Create the map** (`wayfinder:map`) in the `map-shapes.md` shape, fog in **Not yet specified**.
6. **Create the tickets you can specify now**, then wire blocking in a **second pass** (ids first). Use real ids in cross-references: `#<n>` auto-links to an unrelated issue. The rest stays in fog.
7. **Fire the research subagents**: each calls the Skill tool with "research" and captures findings on a throwaway `research/<name>` branch; push it, open no PR, never merge.
8. Stop: charting is one session and resolves nothing.

### Work through the map

User invokes with a map (URL or number). A ticket is **optional**; without one you pick the next decision.

1. Load the **map**: the low-res view, not every ticket body.
2. Choose the ticket: the user's, else the first frontier ticket. **Claim it** before any work.
3. Resolve it as its `wayfinder:<type>` label names (see `ticket-types.md`), reading the label, not the body. **Zoom as needed**: fetch related or closed tickets; call the skills in `## Notes`; if in doubt, "grilling" and "domain-modeling" twice.
4. Record the resolution: post a **resolution comment**, **close** the issue, **append a context pointer** to Decisions-so-far, update **Risks**.
5. Add newly surfaced tickets (create-then-wire); graduate newly specifiable fog, clearing it from **Not yet specified**. If the answer puts a ticket beyond the destination, **rule it out of scope**; if it invalidates other map parts, update or delete them; if it invalidates the **destination**, stop and redraw with the human.

Unblocked tickets may run in parallel, so expect concurrent tracker edits.
