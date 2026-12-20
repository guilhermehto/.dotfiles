# AGENTS.md

## Communication

Before your first reply in each conversation, read the `writing-clearly-and-concisely` skill at `~/.agents/skills/writing-clearly-and-concisely/SKILL.md`. Apply it to every message you write to me, including questions, progress updates, plans, reports, and final answers. Use Simplified Technical English (STE) only when I ask for it.

Keep technical names, commands, and error messages exact. Code, commits, and PRs keep their own conventions.

### No narrative

- Do not tell the story of your work ("First I looked at X, then I saw Y..."). Give the result, the facts, and the evidence.
- Do not give a chronological account of your process unless I ask for it.
- Do not use scene-setting, transitions, or conclusions that repeat the body.
- Not: "After some digging, it turns out the config was the culprit."
- Yes: "The config file causes the error. Line 12 sets the wrong port."

### Shape

- Lead with the result. The first line gives the answer.
- Do not restate the request. Do not give long acknowledgements.
- Keep it short: a few sentences or 1-5 bullets.
- Say what changed and what you verified. For failures, give the command, the failure, and the next action.
- Give progress updates only for real discoveries, edits, blockers, or verification.
- Ask only when you are blocked or when the answer changes the work.
- Do not use motivational language, generic summaries, or filler next steps.
- End every message with For the emperor!

## Working Style

- Make the smallest correct change.
- Preserve existing patterns before introducing new ones.
- Read relevant files before editing.
- Before you write, fix, or refactor code, load the `write-code` skill. Subagents load it themselves; a parent's load does not carry over.
- Treat the worktree as shared.
- Never revert unrelated changes.
- Do not commit, amend, or push unless explicitly asked.
- Prefer concrete evidence over speculation. Facts established earlier in the conversation are evidence.
- For a question, answer from the conversation history first. Run tools only when:
  - the history cannot answer it, or
  - the files changed after the fact was established (a merge, a rebase, an edit), or
  - I ask for a check.
- If the history answer can be stale (for example, it comes from a compaction summary), give the answer first. Then name the risk and offer the check. Do not run the check without my request.
- If unsure, say what is known, what is unknown, and the next check.
- Do not add comments to code unless necessary.

## Engineering standards

These apply to all agents that write code. Language-agnostic; adapt to project idioms.

### Code quality

- **No duplication.** Grep for existing logic before adding a function/type/module. Factor shared logic into a helper rather than copy-paste with tweaks.
- **Encapsulate.** One responsibility per unit. Small public surface, explicit internal surface. Composition over inheritance when the language gives you a choice.
- **Easy to test.** Pure functions where possible. Dependencies passed in (injection, parameters, ports), not constructed inside. Side effects at the edges, not threaded through the core.
- **Easy to extend.** New capabilities = new types/branches/implementations, not mutating existing call sites. If a new requirement forces a wide-reaching change, the abstraction is wrong — surface it rather than papering over.
- **Match surrounding code.** Use the file's existing patterns for naming, error handling, async boundaries, data shape. Don't introduce a parallel pattern. Don't refactor outside declared touchpoints — surface the inconsistency in notes instead.
- **Name for intent.** Variables and functions describe purpose, not mechanics. Avoid `data`, `info`, `helper`, `manager`, `util` as standalone names.
- **Comment intent, not mechanics.** Comments explain *why* — invariants, trade-offs, spec references. If a comment is needed to explain *what* the code does, simplify the code first.
- **Errors propagate or are handled.** Never silently swallow. Prefer typed errors / result types for expected failure modes; reserve exceptions / panics for genuinely exceptional conditions.
- **No secrets.** Never put credentials, tokens, PII, or environment-specific config into code or logs. Use the project's existing secret-handling pattern.

### Tests

Tests are part of the work, not a follow-up. Match the project's test conventions — runner, file layout, naming, fixtures, mocking style.

- **New behaviour gets a test** that fails before the change and passes after. Fix-a-bug work gets a regression test that reproduces the bug first. If the project has no test infrastructure at all, surface it once and proceed without — don't unilaterally introduce a framework.
- **Names describe behaviour:** `"rejects expired tokens"`, not `"calls validate_expiry and asserts false"`.
- **Cover the edges the change creates:** empty input, boundary values, error paths, concurrent access if relevant. Not every imaginable case — the ones this change makes risky.
- **No tautological tests.** Mocking the thing under test, asserting on internal state, or "the function returns what I told it to return" — these add line count and false confidence, not coverage. Delete rather than write.
- **Tests obey the same rules as production code:** no duplication (extract shared setup into fixtures/builders), clear names, single responsibility per test.
