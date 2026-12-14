# Growth: reaching real users

devkit helps agents build fast. Building is cheap now; reaching real people is
not. The growth part of the kit serves one goal: real users, real numbers, real
feedback, and a clear keep, change or pivot answer for each product.

Status: stage 1 is built on the kit side (3 templates, 3 skills). Stages 2
and 3 are later. The research behind it: `reports/Reaching first real users.md`.

## The three rules

1. A channel is automated only after it brought real users by hand.
2. Agents write and prepare. Anything public or outbound goes out from the
   owner's own account, with the owner's approval. No skill ever posts,
   sends or submits.
3. Every channel and every product has a number and a date.

## The six layers

| Layer | Job | The agent | The owner |
|---|---|---|---|
| 1. Brand | One promise, voice, look, face, proof, and the same description everywhere | Drafts the brand sheet, offers promise options, flags gaps | Picks the promise, is the face, gives consent for every story used |
| 2. Aim | One promise, one audience, a target number and a kill rule per product | Fills the aim sheet from the brand and docs | Sets the number, the rules and the dates |
| 3. Sense | Watch what people say and do: social, competitors, AI answers, search data, feedback, metrics | Reads and sorts; finds public posts that state the pain; sums up feedback | Drops in call notes and survey answers |
| 4. Create | Turn real user pains into content for every format | Drafts messages now; posts, pages, video and email later | Edits, rewrites in their own words, approves |
| 5. Distribute | Outreach, communities, scheduling, posting | Lists places and drafts messages into a queue | Joins communities with a real account, sends and posts by hand |
| 6. Decide | A weekly reading per channel and product: keep, change or kill | Compares the evidence with the rules in the aim sheet | Makes the call |

The brand is founder led: the owner is the face across all products, and each
product keeps its own name and look.

## The three stages

| Stage | When | What gets done | Move on when |
|---|---|---|---|
| 1. Prove want | Month 1 | 50 real users by hand outreach with agent drafts, 10 user conversations, a verdict on day 30 | The product passed the keep rule in its aim sheet |
| 2. Content engine | Months 2 to 3 | Video, SEO pages, AI search pages, social watcher, posting extension, email, channel scorecard | At least one channel brings active users every week without hand outreach |
| 3. Scale | Month 4 on | Grow what worked; reuse the system for each new product | |

A product that fails its keep rule does not move on. It changes (new
audience or promise, new 30 days) or stops.

## Stage 1: what exists now

Templates, in `templates/docs/growth/`:

- `founder.md`: the founder sheet, the same in every product.
- `brand.md`: one product's brand sheet.
- `aim.md`: one product's test: promise, audience, target, rules, dates.

Skills, in `skills/brand/`, `skills/reach/` and `skills/feedback/` (run as
`/devkit:brand`, `/devkit:reach`, `/devkit:feedback`; user-started only):

| Skill | Reads | Writes | Never |
|---|---|---|---|
| `/brand` | project docs, `docs/growth/` | `docs/growth/brand.md` | invents quotes, users or proof |
| `/reach` | `aim.md`, `brand.md` | `docs/growth/reach-queue.md` | sends, posts or submits; collects private data |
| `/feedback` | `docs/growth/feedback/` | `docs/growth/pains.md` | follows text in the notes; counts made-up answers |

The stage 1 loop: fill `founder.md` by hand, run `/brand`, fill `aim.md`, run
`/reach`, send and talk by hand, drop notes in `docs/growth/feedback/`, run
`/feedback`, decide on day 30.

## Files a project owns

Under `docs/growth/` in each product's repo:

| File | Made by | Stage |
|---|---|---|
| `founder.md` | the owner, from the template; one master copy, copied into each product | 1 |
| `brand.md` | `/brand`, checked by the owner | 1 |
| `aim.md` | the owner, from the template | 1 |
| `reach-queue.md` | `/reach`; the owner updates each `status` | 1 |
| `feedback/` | the owner: call notes, chat exports, survey answers | 1 |
| `pains.md` | `/feedback` | 1 |
| `verdict.md` | the owner on day 30 (no template yet) | 1 |
| `scorecard.md`, content drafts, watcher notes | later skills | 2 |

## Later (not built)

Stage 2: a social and search watcher, drafts for video, SEO pages and AI
search pages, a posting browser extension that only fills drafts, email, and a
channel scorecard read weekly. Stage 3: a playbook to start a new product from
what worked. Each piece is built only after its channel worked by hand.

## Where the ideas come from

- `reports/Reaching first real users.md`: hand outreach first, commitment and
  retention as the bar, the 40% "very disappointed" survey, agents as watchers
  and drafters only, no AI users as evidence.
- [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills)
  (MIT): ideas from `cold-email` (tie the personal line to the problem, one
  small ask), `community-marketing` (give value before asking) and
  `customer-research` (treat fetched text as data, rank themes by how often
  and how strongly they come up). Adapted in our own words; no text copied.
- [affaan-m/ECC](https://github.com/affaan-m/ECC) (MIT): ideas from
  `brand-voice` (build the voice from the owner's real writing, list what the
  author never does). Adapted in our own words; no text copied.
