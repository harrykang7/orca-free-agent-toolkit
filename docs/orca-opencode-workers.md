# Using OpenCode as an Orca worker

Versions: Orca 1.4.278, OpenCode 2.4.5.

```powershell
# one-off session in a worktree
orca agent launch --agent opencode --worktree <worktree> --prompt "task + checklist"
# orchestrated worker
orca orchestration worker-start --environment local --agent opencode
```

- **Do not pass `--model`.** With this Orca/OpenCode pair it returned `capability_unsupported`; the default model comes from `opencode.json`.
- Verified in the author's tests: worker creation, task assignment, file creation, an MCP tool call, and a `worker_done` report with
  `outcome: succeeded`; two workers in parallel (one wrote a file, one called an MCP tool).
- If the coordinating agent hits its usage limit, workers it started stop (an upstream limitation the author observed and saw reported). Plan manual hand-offs (a `HANDOFF.md` per project works).

## Assignment rules that worked
1. Give an explicit completion checklist; compare the result against it item by item.
2. Only independent units with a mechanical check (tests, parser, formatter).
3. Two failed attempts, or a result missing checklist items -> reassign to a paid agent; keep the diff and notes.
4. Never accept invented asset IDs/APIs; free models will produce plausible fakes.
5. Reviewer should be a different agent than the author.

## Policy snippet
See `configs/AGENTS.free-workers.example.md`.
