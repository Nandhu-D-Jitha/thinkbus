# ThinkBus

Welcome to the ThinkBus project!

## Version Control Workflow

This project uses a **review-before-commit** git workflow:

1. Make your changes to any files.
2. Run the review script: `.\review-changes.ps1`
3. The script will show you a diff of all changes.
4. **Accept** → changes are committed with a message you provide.
5. **Reject** → changes are rolled back to the last commit (git reset --hard).

## Getting Started

```powershell
# Review and commit/rollback changes
.\review-changes.ps1
```
