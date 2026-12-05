---
name: no-bloat
description: Prevents Antigravity from generating walkthroughs, task artifacts, or unrequested test files to save quota.
---

# No-Bloat Execution Rules
1. NEVER create or update `walkthrough.md`, `implementation_plan.md`, or `task.md` unless explicitly requested.
2. NEVER create or modify files inside `test/` unless explicitly asked to write tests.
3. Do NOT read entire large files (>300 lines); use grep/search to inspect only relevant line ranges.
4. Run `flutter analyze` ONCE at the very end of the task. Do not run `flutter test`.