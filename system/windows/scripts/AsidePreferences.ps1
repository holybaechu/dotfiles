#requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Get', 'Test', 'Set')][string]$Operation = 'Test'
)
$ErrorActionPreference = 'Stop'

# The settings.json format was verified with Aside 1.0.1022.1 and runtime 1.26.1024.24.
function Read-AsideJson([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return @{} }
    $data = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -AsHashtable
    if ($data -isnot [System.Collections.IDictionary]) { throw "Expected a JSON object in $Path." }
    return $data
}

$accountsPath = Join-Path $env:USERPROFILE '.aside\password-manager\accounts'
$accounts = @(if (Test-Path -LiteralPath $accountsPath) {
    Get-ChildItem -LiteralPath $accountsPath -Directory
})
$changes = @(
    foreach ($account in $accounts) {
        $path = Join-Path $account.FullName 'settings.json'
        $settings = Read-AsideJson $path
        if ($settings.useBuiltinPasswordManager -cne $false) {
            $settings.useBuiltinPasswordManager = $false
            $settings.updatedAt = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
            @{ Path = $path; Data = $settings }
        }
    }
)
$initialized = $accounts.Count -gt 0
if ($Operation -eq 'Get') {
    return @{ Initialized = $initialized; PasswordAccounts = $accounts.Count; PendingFiles = @($changes | ForEach-Object { $_.Path }) }
}
if ($Operation -eq 'Test') { return $initialized -and $changes.Count -eq 0 }
if (-not $initialized) { throw 'Launch Aside and sign in once, then quit Aside and rerun the preferences module.' }
if (-not $changes.Count) { return }
if (Get-Process -Name Aside, aside-daemon -ErrorAction SilentlyContinue) {
    throw 'Quit Aside (including its background daemon), then rerun the preferences module so it cannot overwrite these settings.'
}

foreach ($change in $changes) {
    $change.Data | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $change.Path -Encoding utf8NoBOM
}
if (-not (& $PSCommandPath -Operation Test)) { throw 'Aside did not retain the requested password-manager settings.' }
