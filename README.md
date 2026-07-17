# claude-ops

**Run your Claude Code agent unattended.** A small kit of zero-dependency tools that keep an AI coding agent working while you're away — resuming after limits, remembering what it did, and not repeating its mistakes.

[한국어](README.ko.md)

![Tools](https://img.shields.io/badge/tools-3-blue)
![Dependencies](https://img.shields.io/badge/runtime%20deps-0-brightgreen)
![Tokens to run](https://img.shields.io/badge/tokens%20to%20watch-0-brightgreen)
![License](https://img.shields.io/badge/license-MIT-green)

---

AI coding agents are great at *doing* work and terrible at *staying* at it. They stop dead on a usage limit. They forget how they solved something last month. They make the same mistake twice because nothing remembers the first time.

`claude-ops` is three small tools that fill those gaps. Each does one thing, installs on its own, has zero runtime dependencies, and — crucially — **spends no tokens just to watch.** They read local logs and files; the model is only ever called to do real work.

| Tool | The gap it fills | One line |
|---|---|---|
| **[afterlimit](https://github.com/dawith-ai/afterlimit)** | Agent stops on a usage limit and the hours until reset are wasted | Resumes your parked sessions the moment the limit resets |
| **[recall](https://github.com/dawith-ai/recall)** | "I solved this before — which session?" | Full-text search across every past session, in milliseconds |
| **[guard](https://github.com/dawith-ai/guard)** | The agent repeats a mistake it already made | A regression ledger it checks before working, records to when it slips |

Together they turn "babysit the agent" into "check on it when you feel like it."

## The 3am story

You queue up work on Friday evening and close the laptop.

1. The agent runs until it hits the usage limit at 11pm and stops.
2. **afterlimit** notices the reset at 4am and resumes the parked session — with its in-progress todo list intact.
3. Before touching the auth module, the agent runs **guard check "auth"** and sees it broke re-auth here once before; it applies the recorded rule instead of repeating the bug.
4. Monday morning you run **recall search "what shipped over the weekend"** and read back exactly what happened.

No tokens were spent watching. Only the actual work cost anything.

## Install

Each tool stands alone — install only what you want:

```bash
pip install git+https://github.com/dawith-ai/afterlimit    # limit-resume (+ background scheduler)
pip install git+https://github.com/dawith-ai/recall        # session search
pip install git+https://github.com/dawith-ai/guard         # regression ledger
```

Or install the whole kit at once:

```bash
git clone https://github.com/dawith-ai/claude-ops && cd claude-ops
./install.sh            # installs all three (skips any you already have)
```

Every tool needs only **Python 3.11+** and the `claude` CLI. No other dependencies, on macOS or Linux.

## Design principles

The whole kit follows the same three rules — that consistency is the point:

- **Zero tokens to observe.** Watching, searching, and checking all read local state. The model is called only to perform work you asked for. Cost scales with work done, never with time spent monitoring.
- **Zero runtime dependencies.** Standard library only, every tool. Nothing to audit, nothing to break on install, no license entanglements — which also makes the whole kit trivial to vet.
- **Correct across timezones and languages.** Reset times, timestamps, and search all work the same in Seoul, New York, or Berlin — including Korean full-text search, which naïve tools get wrong.

Each tool is small, pure at its core, and covered by tests (`pytest -q`) with CI across macOS/Linux and Python 3.11–3.13.

## Optional: token savings

If you already use a token-reducing proxy for your coding agent, `claude-ops` composes cleanly with it — the kit adds no token cost of its own, so any savings your proxy provides carry straight through. (Such proxies are third-party and not part of this kit.)

## Roadmap

- A unified `claude-ops` command that fronts all three.
- `recall` as an MCP server, so the agent can search its own history.
- Adapters for other coding-agent CLIs (the limit-parsing and ledger cores are agent-agnostic).

Contributions welcome — each tool has `good first issue`-friendly surface area.

## License

[MIT](LICENSE). Not affiliated with or endorsed by Anthropic.
