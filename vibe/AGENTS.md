# Git workflow for AI agents

Direct instructions from the user take precedence over this file.

When making changes inside a Git repository:

- Read the applicable repository instructions and any contributing guide, such
  as `CONTRIBUTING.md`, before choosing the workflow. Follow the guide's
  branching, commit, and PR/MR conventions when present.
- Complete the requested work and run the relevant checks before committing.
  Commit the task-related changes by default once done, unless the user
  explicitly asks you not to commit. Do not include unrelated changes or
  sensitive information.
- Do not commit directly to a branch known to be protected. Create a small,
  focused local branch before committing and suggest a PR/MR.
- Do not push anything or open a PR/MR unless the user explicitly asks. Offer
  or suggest the next step instead.
- When creating a branch, use `main` (or the repository's default branch) for
  independent work. Stack the new branch on the current branch when the work
  depends on or logically belongs to that branch's changes. Keep unrelated work
  unstacked, and ask when the appropriate base is unclear.
