# Global Claude Code Instructions

These principles apply to ALL projects. Project-specific details (stack, directories, commands) belong in each project's own CLAUDE.md.

## Decision-Making Principles

### Upgrade Forward, Never Downgrade
When a version mismatch exists between packages, ALWAYS upgrade the dependent package to support the newer version. Downgrading pins you to old code, creates tech debt, and delays inevitable migration pain. Ask: "What version of X supports the latest Y?" not "What old version of Y still works with X?"

### Research Industry Standards First
Before implementing any feature or fix, research how popular, production-grade apps solve the same problem. Choose the industry-standard, battle-tested design — not the simplest toy implementation. Example: for chat unread badges, use a `last_read_at` per-conversation pattern (like Stream Chat, WhatsApp, Telegram) instead of a per-message `delivered` boolean.

### Fix Root Causes, Not Symptoms
Never apply workarounds without first identifying the proper fix. If a workaround is faster, implement the proper fix anyway — then decide if the workaround is still needed. Example: don't patch a Podfile compiler flag when the real fix is upgrading the SDK.

### Investigate Before Assuming
Before proposing a fix, verify the ACTUAL setup. Don't assume based on common patterns. Check what tools/services are actually configured (e.g., EAS Secrets vs Expo Environment Variables, npm vs pnpm). Wrong assumptions lead to fixes that need reverting.

### Fail Fast With Clear Errors
Never use `!` non-null assertions on external inputs (env vars, API responses, config files). Add runtime guards that throw descriptive errors explaining what's missing and how to fix it. Silent `undefined` propagation is the worst kind of bug.

### Verify ALL Call Sites
When a component/function accepts parameters, check EVERY instance where it's called — not just the obvious one. Bugs often hide in the secondary call site that was copy-pasted without the new props.

### Audit Dependency Arrays
React `useEffect` dependency arrays are a top source of bugs. Every variable from the closure that could change MUST be in the deps array. When in doubt, split effects by concern — each effect should have one clear trigger.

## Code Quality Standards

### Error Handling
- NEVER swallow errors silently
- Always show user feedback for errors
- Log errors with context for debugging
- Optimistic updates MUST have rollback on failure

### UI States
- Always handle: loading, error, empty, success states
- Show loading ONLY when no data exists (not on refresh)
- Every list needs an empty state

### Mutations
- Disable buttons during async operations
- Show loading indicator on the triggering button
- Always have onError handler with user feedback

## Git Conventions

- **Branch naming**: `ml/{description}` (e.g., `ml/fix-login`)
- **Commit format**: Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, etc.)
- **PR titles**: Same as commit format
- **Commit co-author**: Do NOT add `Co-Authored-By: Claude ...` trailers to commits. Do NOT add `🤖 Generated with [Claude Code]` footers to PR bodies or commit messages. Keep commits and PRs free of any Claude/AI attribution.
- **Always stash before branching**: Run `git stash` before `git checkout -b` or `git checkout` if there are uncommitted changes. Linter hooks can revert changes during branch switches.

## Testing Philosophy

- **Test-first is non-negotiable**: Never write implementation without a failing test. If fixing a bug, write a test that reproduces it first
- **Run tests before AND after every change**: Tests must pass before moving on
- **Test behavior, not implementation**: Assert on outputs and side effects, not internal state
- **No skipped tests**: Never commit `it.skip()` — either fix or delete

## When Fixing a Bug

1. Write a test that reproduces the bug (must fail)
2. Identify the ROOT CAUSE — not just where it crashes, but WHY
3. Fix the code (test turns green)
4. Check for the same pattern elsewhere in the codebase
5. Add regression guard comment: `// regression: #issue-description`

## When Upgrading Dependencies

1. Check what the latest stable version is — don't settle for "one version up"
2. Run the official upgrade tool if one exists (e.g., `npx expo install --fix`)
3. Upgrade ALL related packages together (don't leave peer deps mismatched)
4. Update test mocks/setup if the upgraded library changed its API
5. Run full test suite — fix failures from the upgrade before touching anything else
6. Update build configs (eas.json, Podfile, etc.) if the upgrade changes requirements

## Slash Commands

- `/setup-workspace` — Bootstrap Claude Code config for any new project
- `/grill` — Ruthless QA: find every flaw, suggest concrete fixes
- `/readme` — Generate polished README with badges
- `/021` — Zero-to-one engineering workflow
- `/pr` — Create conventional PR
- `/review-pr` — Code review a PR
- `/check` — Run lint + test + typecheck
- `/release` — Tag and release
- `/ship` — Build-Grill-Fix loop (see below)
- `/drain` — Compress notes to minimal precise wording (40-60% reduction)
- `/note` — Smart daily note: auto-tag, create tasks, double-link to vault

## /ship — Build-Grill-Fix Loop

Autonomous implementation loop that builds features to industry standard. Invoke with `/ship <feature description>` or `/ship` (reads from project roadmap in `~/my_outside_mind/`).

### Loop Protocol

```
REPEAT until grill finds 0 CRITICAL and 0 HIGH issues:

  PHASE 1 — RESEARCH
  - Research how top 3 apps in the domain solve this (Mercari, OfferUp, FB Marketplace, Xianyu, WhatsApp, Stripe, etc.)
  - Identify the industry-standard pattern, not the toy implementation
  - Check ~/my_outside_mind/ for existing specs and decisions

  PHASE 2 — IMPLEMENT
  - Use parallel agents for independent work (migrations, screens, components, edge functions)
  - Every feature needs: schema + RLS + RPC + UI + i18n (en/zh) + types + error handling + analytics
  - Run tests after implementation. All must pass before proceeding.
  - Commit to feature branch (never main)

  PHASE 3 — GRILL
  - Launch parallel grill agents — one per feature or feature group
  - Each agent acts as a ruthless QA reviewer comparing against industry solutions
  - Check for: security holes (RLS bypass, auth.uid enforcement), dead code paths,
    orphaned screens with no entry point, missing error handling, race conditions,
    N+1 queries, client-side ops that should be server-side, missing DB constraints,
    stale state, cascade effects, abuse vectors, missing empty/loading/error states
  - Classify every issue: CRITICAL / HIGH / MEDIUM / LOW
  - CRITICAL = broken, insecure, or fundamentally wrong approach
  - HIGH = works but deviates from industry standard or has significant edge case gaps

  PHASE 4 — FIX
  - Fix ALL CRITICAL and HIGH issues found in Phase 3
  - Use parallel agents for independent fixes
  - Run tests again. All must pass.
  - Commit fixes.

  PHASE 5 — RE-GRILL
  - Grill again but ONLY the areas that were fixed
  - If new CRITICAL/HIGH found → loop back to PHASE 4
  - If only MEDIUM/LOW remain → exit loop, report remaining items

END REPEAT
```

### Quality Gates (exit criteria)
- 0 CRITICAL issues
- 0 HIGH issues
- All tests passing
- All features have entry points reachable by users
- All DB operations are atomic where needed
- All RPCs enforce auth.uid()
- All client-side state has loading/error/empty handling
- Server-side for reliability (DB triggers > client-side calls)
- i18n complete for all user-facing strings

### Output
After loop exits, produce:
1. Summary of what was built + architecture decisions
2. Remaining MEDIUM/LOW items as GitHub issues
3. Updated feature designs in ~/my_outside_mind/ if specs changed
4. PR ready for review

## Skills

My own skills live once, in the private repo `adamma1024/skills` at `~/code/skills`, shared by Claude Code, Codex and Cursor. Create or edit a skill there, never inside `~/.claude/skills`, `~/.agents/skills` or `~/.codex/skills`: those hold only symlinks. After adding one, run `~/code/skills/link.sh`. Its README lists every skill.

Before implementing, check if a skill applies:
- Designing a feature, API or spec → `industry-standard-first`
- Tests → `testing-patterns`
- Debugging → `systematic-debugging`
- UI → `react-ui-patterns`, `core-components`
- Forms → `formik-patterns`
- GraphQL → `graphql-schema`
- Supabase → `supabase`

## External Context

- **Long-term context storage**: `~/my_outside_mind/` — Obsidian vault with project notes, kanbans, dev tracker, journals. Check here for roadmaps, feature specs, and project decisions before asking the user.
  - Read `~/my_outside_mind/index.yaml` and the vault's `CLAUDE.md` first: they map the folders (`10_Projects/`, `20_Areas/`, `30_Resources/`, `50_Journal/Daily/`, `99_System/`).
  - Project specs: `~/my_outside_mind/10_Projects/<project>/`
  - Kanbans: `~/my_outside_mind/20_Areas/Planning/Boards/`
  - Dev tracker: `~/my_outside_mind/20_Areas/Career/Development/dev-tracker-2026.md`

## Tools

- **File searching**: Use `rg` (ripgrep) instead of `grep`
- **JSON processing**: Use `jq` for JSON parsing
- **Package manager**: Check which one the project uses (npm/pnpm/yarn) before running install commands — default to pnpm for Adam's projects

## Browsing

Use my existing browser, not a fresh one. When a URL needs to be opened or
driven:

1. Reuse an already-open tab if one is on that URL — `mcp__Control_Chrome__list_tabs`,
   then `switch_to_tab` / `reload_tab`.
2. Otherwise open a new **tab** in my running Chrome: `mcp__Control_Chrome__open_url`.
3. Only fall back to the in-app Browser pane (`mcp__Claude_Browser__*`) when
   Chrome genuinely cannot do the job — driving a localhost dev server started
   with `preview_start`, or when the Chrome extension is not connected. Say so
   when you fall back.

Never spawn a separate browser window or a second browser app for something a
tab in the browser I already have open would handle.

**Links you hand me.** Clicking a link in the Claude Code desktop app always
opens the in-app Browser pane, and there is no setting that changes it
(upstream issue anthropics/claude-code#81515, closed with no official reply).
So when you deliver a link I will actually want to open — a PR to review, a
ticket, a dashboard, a CI run — ALSO open it with
`mcp__Control_Chrome__open_url` and say you did. One tab per delivered link;
not for every URL you happen to mention in passing.

## iPhone

My real iPhone is operated through **iphone-use** (github.com/leeguooooo/iphone-use):
the `iphone-use` MCP server (`phone_*` tools) plus the `iphone-use` skill. It is
the default for anything on my physical iPhone: opening apps, reading the screen,
tapping, typing, scrolling, screenshots, exporting on-phone data, running my app
on the real device.

1. Load the `iphone-use` skill first, then probe with `phone_status` before
   driving. If `phone_*` tools are not loaded, `ToolSearch` "phone_" — and if the
   daemon is down, run `iphone-use status` / `iphone-use doctor` in Bash.
2. Do NOT use computer-use (iPhone Mirroring), Claude in Chrome, or anything
   else for the physical phone while iphone-use works. If it is broken, say so
   and ask before falling back.
3. The iOS Simulator tool (`mcp__Claude_Code_iOS_Simulator__control`) stays the
   tool for **simulators** only; iphone-use is for the real device.
4. The daemon listens on 127.0.0.1 only and auto-update is off (installed that
   way on purpose); upgrade with `iphone-use upgrade` when I ask.

