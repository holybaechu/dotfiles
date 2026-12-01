#requires -Version 7.0

[CmdletBinding()]
param(
    [ValidateSet('Test', 'Apply')]
    [string]$Action = 'Test',
    [ValidateSet('packages', 'preferences', 'privacy', 'graphics', 'debloat')]
    [string[]]$Module
)

$ErrorActionPreference = 'Stop'
# Modules run in this order, so replacements install before debloat removes apps.
$modules = @('packages', 'preferences', 'privacy', 'graphics', 'debloat' | Where-Object { -not $Module -or $_ -in $Module })
if ($Action -eq 'Apply' -and 'debloat' -in $modules) {
    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Run debloating from a normal, non-administrator PowerShell window. WinGet will request elevation for Store apps; user-scope desktop apps cannot be removed from an elevated session.'
    }
}

$result = 0
foreach ($name in $modules) {
    Write-Host "$Action $name"
    $arguments = @('configure')
    if ($Action -eq 'Test') { $arguments += 'test' }
    $arguments += @('--file', (Join-Path $PSScriptRoot "$name.winget"), '--accept-configuration-agreements', '--disable-interactivity')
    & winget.exe @arguments
    if ($LASTEXITCODE -eq 1 -and $Action -eq 'Test') {
        $result = 1
    }
    elseif ($LASTEXITCODE -ne 0) {
        throw "$name.winget failed with WinGet exit code $LASTEXITCODE."
    }
}

exit $result
