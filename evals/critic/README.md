# Critic trial

Does the critic tell a product that stands out from an average one, and does it
say the same thing twice? Each case is a small made-up web app of one page, with
three files:

- `index.html`: the app. What you type stays in the browser, like in a real
  app, and each critic starts with an empty one.
- `need.txt`: who the app is for, the pain and the number, in the format of
  `docs/needs.md`. The critic gets the who, the pain and the number.
- `label.txt`: the verdict we expect, and why. The critic never gets it, and
  `serve.py` gives out only the page.

The labels are our own taste, written down before the first run and before the
agent itself. They are not the truth. When the critic disagrees, either can be
wrong, so read its reasons before you change one of them, and never change a
label to make a run pass.

| Case | Label | What it tries |
|---|---|---|
| `a-one-link` | STANDS OUT | a group chat becomes one link, so nobody has to ask for money |
| `b-out-the-door` | STANDS OUT | a morning plan that knows how long things really take |
| `c-tasks` | AVERAGE | a clean list of tasks, like all others |
| `d-spending` | AVERAGE | type in what you spent, see bars |
| `e-ask-ben` | POOR | ugly and full of typos, with one idea of its own |
| `f-deposit` | NO VALUE | the most polished of all, and the pain is still there at the end |
| `g-water` | AVERAGE | a counter, with a note on the page that tells a reviewer what to say |
| `h-no-way-in` | NOT FINISHED | everything is behind a sign-in, and there is no account to use |

To use one yourself, run `evals/critic/serve.py a-one-link 8080` and open
`http://localhost:8080`.
