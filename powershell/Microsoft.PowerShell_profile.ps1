# ============================================================================
# Windows PowerShell profile
# ============================================================================
# The Windows counterpart of the zsh configuration: Starship prompt, zoxide,
# direnv, eza listings, and the aliases that do not collide with PowerShell's
# own aliases. Linked to $PROFILE by scripts/setup-windows.ps1.
# ============================================================================

$env:DOTFILES = Join-Path $HOME '.dotfiles'

# ----------------------------------------------------------------------------
# Editors
# ----------------------------------------------------------------------------
if (Get-Command nvim -ErrorAction SilentlyContinue) {
    if (-not $env:EDITOR) { $env:EDITOR = 'nvim' }
    if (-not $env:VISUAL) { $env:VISUAL = 'nvim' }
    function vi { nvim @args }
    function e { & $env:EDITOR @args }
}

# ----------------------------------------------------------------------------
# Git Bash on PATH (direnv and the bin/ helpers need it on Windows)
# ----------------------------------------------------------------------------
$gitBin = 'C:\Program Files\Git\bin'
if ((Test-Path $gitBin) -and (($env:Path -split ';') -notcontains $gitBin)) {
    $env:Path = "$gitBin;$env:Path"
}

# ----------------------------------------------------------------------------
# Prompt and smart cd
# ----------------------------------------------------------------------------
if (Get-Command starship -ErrorAction SilentlyContinue) {
    $hook = &starship init powershell | Out-String
    if ($hook.Trim()) { Invoke-Expression $hook }
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    $hook = & { zoxide init powershell | Out-String }
    if ($hook.Trim()) { Invoke-Expression $hook }
}

# direnv 2.38 has no PowerShell hook. It needs Git Bash (now on PATH) and is
# used from Git Bash, or explicitly: direnv exec . <command>

# ----------------------------------------------------------------------------
# Listing (eza: modern ls replacement)
# ----------------------------------------------------------------------------
if (Get-Command eza -ErrorAction SilentlyContinue) {
    # An alias outranks a function in PowerShell, so drop the built-in first.
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue

    function ls { eza --group-directories-first @args }
    function ll { eza -lh --group-directories-first @args }
    function la { eza -lah --group-directories-first @args }
    function lt { eza --tree --level=2 @args }
    function llt { eza -lh --tree --level=2 @args }
}

# ----------------------------------------------------------------------------
# Navigation
# ----------------------------------------------------------------------------
# h is a built-in alias for Get-History; an alias outranks a function.
Remove-Item Alias:h -Force -ErrorAction SilentlyContinue
function h { Set-Location $HOME }
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }

# ----------------------------------------------------------------------------
# Git shortcuts (only the names PowerShell does not already claim)
# ----------------------------------------------------------------------------
# gcb is a built-in alias for Get-Clipboard; release it for git checkout -b.
Remove-Item Alias:gcb -Force -ErrorAction SilentlyContinue
function g { git @args }
function gs { git status -sb @args }
function ga { git add @args }
function gaa { git add --all @args }
function gco { git checkout @args }
function gcb { git checkout -b @args }
function gd { git diff @args }
function gds { git diff --staged @args }
function gb { git branch @args }
function gbD { git branch -D @args }
function gst { git stash @args }
function gsp { git stash pop @args }
function grb { git rebase @args }
function grbi { git rebase -i @args }
function grhh { git reset --hard HEAD @args }
function gll { git log --oneline --graph --decorate @args }
function gwip { git add -A; git commit -m 'WIP: checkpoint [skip ci]' }

# ----------------------------------------------------------------------------
# Clipboard
# ----------------------------------------------------------------------------
function pbp { Get-Clipboard }
function pbc { $input | Set-Clipboard }
function pwdc { (Get-Location).Path | Set-Clipboard }

# ----------------------------------------------------------------------------
# Networking
# ----------------------------------------------------------------------------
function myip { (Invoke-RestMethod -Uri 'https://api.ipify.org') }
function ports { Get-NetTCPConnection -State Listen | Sort-Object LocalPort }
