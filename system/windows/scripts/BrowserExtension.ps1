#requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Get', 'Test', 'Set')][string]$Operation = 'Test',
    [Parameter(Mandatory)][ValidateSet('1Password', 'uBlockOriginLite')][string]$Extension
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\RegistryState.ps1"

# Aside's Windows build reads Chromium's shared Google\Chrome extension key.
$extensionIds = @{
    '1Password' = 'aeblfdkhhhdcdjpifhhbdiojplfjncoa'
    uBlockOriginLite = 'ddkjiahejlhfcafbddmgiahcphecmpfh'
}
$setting = @{
    Path = "HKLM:\Software\WOW6432Node\Google\Chrome\Extensions\$($extensionIds[$Extension])"
    Name = 'update_url'
    Kind = 'String'
    Value = 'https://clients2.google.com/service/update2/crx'
}
if ($Operation -eq 'Get') { return Get-RegistryState $setting }
if ($Operation -eq 'Test') { return Test-RegistrySetting $setting }
Set-RegistrySetting $setting
