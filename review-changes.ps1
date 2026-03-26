# ============================================================
#  ThinkBus - Review Changes Script
#  Usage: .\review-changes.ps1
#
#  - Shows a diff of all current changes vs last commit
#  - Accept  → prompts for a commit message and commits
#  - Reject  → hard-resets to last commit (rollback)
# ============================================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ThinkBus — Change Review" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ── Check if inside a git repo ──────────────────────────────
if (-not (git rev-parse --is-inside-work-tree 2>$null)) {
    Write-Host "ERROR: Not inside a git repository." -ForegroundColor Red
    exit 1
}

# ── Stage all changes so diff is meaningful ──────────────────
git add -A

# ── Check for any changes ────────────────────────────────────
$status = git status --porcelain
if (-not $status) {
    Write-Host "No changes detected. Working tree is clean." -ForegroundColor Green
    Write-Host ""
    exit 0
}

# ── Show status summary ──────────────────────────────────────
Write-Host "Changed files:" -ForegroundColor Yellow
git status --short
Write-Host ""

# ── Show full diff ───────────────────────────────────────────
Write-Host "---- DIFF -------------------------------------------------------" -ForegroundColor DarkGray
git diff --cached
Write-Host "-----------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

# ── Ask user ─────────────────────────────────────────────────
$decision = Read-Host "Do you want to ACCEPT or REJECT these changes? [accept/reject]"
$decision = $decision.Trim().ToLower()

switch ($decision) {
    "accept" {
        Write-Host ""
        $msg = Read-Host "Enter a commit message"
        if ([string]::IsNullOrWhiteSpace($msg)) {
            $msg = "Update $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
        }
        git commit -m "$msg"
        Write-Host ""
        Write-Host "✔ Changes committed successfully!" -ForegroundColor Green
        Write-Host "  Message: $msg" -ForegroundColor Gray
    }
    "reject" {
        Write-Host ""
        git restore --staged .   # unstage
        git restore .            # discard working-tree changes
        # Remove any untracked files that were added
        git clean -fd --quiet
        Write-Host "✘ Changes rejected and rolled back to last commit." -ForegroundColor Red
    }
    default {
        Write-Host ""
        Write-Host "Invalid input '$decision'. Please type 'accept' or 'reject'." -ForegroundColor Yellow
        Write-Host "No changes were made. Run the script again." -ForegroundColor Yellow
        # Unstage so we don't leave things staged on invalid input
        git restore --staged .
    }
}

Write-Host ""
