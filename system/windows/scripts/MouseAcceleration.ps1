#requires -Version 7.0
[CmdletBinding()]
param([ValidateSet('Get', 'Test', 'Set')][string]$Operation = 'Test')
$ErrorActionPreference = 'Stop'
if (-not ('Dotfiles.MouseAcceleration' -as [type])) {
    Add-Type -Namespace Dotfiles -Name MouseAcceleration -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll", EntryPoint = "SystemParametersInfoW")]
public static extern bool SystemParametersInfo(uint action, uint parameter,
    [System.Runtime.InteropServices.In, System.Runtime.InteropServices.Out] int[] values, uint flags);
'@
}

# SPI_GETMOUSE returns two thresholds followed by the acceleration setting.
$values = [int[]]::new(3)
if (-not [Dotfiles.MouseAcceleration]::SystemParametersInfo(0x0003, 0, $values, 0)) {
    throw 'Could not read the Windows mouse acceleration preference.'
}
if ($Operation -eq 'Test') { return -not $values[2] }
if ($Operation -eq 'Set' -and $values[2]) {
    $values[2] = 0
    # SPI_SETMOUSE with SPIF_UPDATEINIFILE | SPIF_SENDCHANGE persists and applies it.
    if (-not [Dotfiles.MouseAcceleration]::SystemParametersInfo(0x0004, 0, $values, 3)) {
        throw 'Could not update the Windows mouse acceleration preference.'
    }
    if (-not [Dotfiles.MouseAcceleration]::SystemParametersInfo(0x0003, 0, $values, 0)) {
        throw 'Could not read the Windows mouse acceleration preference.'
    }
    if ($values[2]) {
        throw 'Windows did not retain the requested mouse acceleration preference.'
    }
}
[bool]$values[2]
