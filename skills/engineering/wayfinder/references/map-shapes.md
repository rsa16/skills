# Wayfinder map and ticket shapes

Load this when creating a map or a ticket. It is a shape, not a ceremony: fill what the effort needs, and keep the headings the tracker operations and later sessions depend on.

## The map body

The whole map at low resolution, loaded once per session. Open tickets are **not** listed: they are open child issues, found by query.

```markdown
## Destination

<what reaching the end of this map looks like: the spec, decision, or change this effort is finding its way to. One or two lines; every session orients to it before choosing a ticket.>

## Budget

<the timebox or ticket cap agreed with the human before charting. A real limit, not "as long as it takes": when it is spent, charting stops.>

## Risks

<!-- decisions or assumptions that could invalidate the destination -->

- <risk>: <what it would invalidate>; <how you would notice>; settled by [<ticket title>](link)

## Notes

<domain; skills every session should consult; standing preferences for this effort>

## Decisions so far

<!-- the index: one line per closed ticket, enough to judge relevance, then zoom the link for the detail the ticket holds -->

- [<closed ticket title>](link): <one-line gist of the answer>

## Not yet specified

<!-- in-scope fog you can't ticket yet; graduates as the frontier advances -->

## Out of scope

<!-- work ruled beyond the destination; closed, never graduates -->
```

## The ticket body

Each ticket is a **child issue** of the map; the tracker's issue id is its identity. Its body is the question, sized to one 100K token agent session:

```markdown
## Question

<the decision or investigation this ticket resolves>
```

The answer is not part of the body. It is recorded on resolution as a resolution comment, with a context pointer appended to the map's Decisions-so-far. Assets created while resolving a ticket are linked from the issue, not pasted in.
