#requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Get', 'Test', 'Set')][string]$Operation = 'Test',
    [Parameter(Mandatory)][ValidateSet('User', 'UserPolicy', 'Machine')][string]$Context
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\RegistryState.ps1"
$version = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
$build = [int]$version.CurrentBuild
if ($build -lt 22000) { throw 'These selected preferences require Windows 11.' }
$unsupported = @()

if ($Context -eq 'User') {
    $advanced = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    $content = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
    $rows = @(
        ,@($advanced, 'LaunchTo', 1)
        ,@('HKCU:\Software\Classes\CLSID\{f874310e-b6b7-47dc-bc84-b9e6b38f5903}', 'System.IsPinnedToNameSpaceTree', 0)
        ,@('HKCU:\Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}', 'System.IsPinnedToNameSpaceTree', 0)
        ,@($advanced, 'MultiTaskingAltTabFilter', 3)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize', 'AppsUseLightTheme', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize', 'SystemUsesLightTheme', 0)
        ,@($advanced, 'SnapAssist', 1)
        ,@($advanced, 'EnableSnapBar', 1)
        ,@($advanced, 'EnableSnapAssistFlyout', 1)
        ,@($advanced, 'ShowTaskViewButton', 0)
        ,@($advanced, 'TaskbarMn', 0)
        ,@($advanced, 'TaskbarAl', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Search', 'SearchboxTaskbarMode', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Search', 'BingSearchEnabled', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings', 'IsDynamicSearchBoxEnabled', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings', 'IsMSACloudSearchEnabled', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings', 'IsAADCloudSearchEnabled', 0)
        ,@($content, 'SilentInstalledAppsEnabled', 0)
        ,@($content, 'SubscribedContent-338393Enabled', 0)
        ,@($content, 'SubscribedContent-353698Enabled', 0)
        ,@($advanced, 'Start_AccountNotifications', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications', 'EnableAccountNotifications', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested', 'Enabled', 0)
        ,@('HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy', 'HasAccepted', 0)
        ,@('HKCU:\Software\Microsoft\Input\TIPC', 'Enabled', 0)
        ,@('HKCU:\Software\Microsoft\InputPersonalization', 'RestrictImplicitInkCollection', 1)
        ,@('HKCU:\Software\Microsoft\InputPersonalization', 'RestrictImplicitTextCollection', 1)
        ,@('HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore', 'HarvestContacts', 0)
        ,@('HKCU:\Software\Microsoft\Personalization\Settings', 'AcceptedPrivacyPolicy', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo', 'Enabled', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy', 'TailoredExperiencesWithDiagnosticDataEnabled', 0)
        ,@($advanced, 'Start_IrisRecommendations', 0)
        ,@($advanced, 'ShowSyncProviderNotifications', 0)
        ,@($content, 'SubscribedContent-338388Enabled', 0)
        ,@($content, 'SubscribedContent-338389Enabled', 0)
        ,@($content, 'SubscribedContent-353694Enabled', 0)
        ,@($content, 'SubscribedContent-353696Enabled', 0)
        ,@($content, 'SubscribedContent-310093Enabled', 0)
        ,@($content, 'SystemPaneSuggestionsEnabled', 0)
        ,@($content, 'SoftLandingEnabled', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement', 'ScoobeSystemSettingEnabled', 0)
        ,@('HKCU:\Software\Microsoft\Siuf\Rules', 'NumberOfSIUFInPeriod', 0)
        ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR', 'AppCaptureEnabled', 0)
        ,@('HKCU:\System\GameConfigStore', 'GameDVR_Enabled', 0)
        ,@('HKCU:\Software\Microsoft\GameBar', 'UseNexusForGameBarEnabled', 0)
    )
    if (-not ('Dotfiles.SelectedPreferences' -as [type])) {
        Add-Type -Namespace Dotfiles -Name SelectedPreferences -MemberDefinition @'
[System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
private struct StickyKeys { public uint Size; public uint Flags; }
[System.Runtime.InteropServices.DllImport("user32.dll", EntryPoint="SystemParametersInfoW", SetLastError=true)]
private static extern bool Read(uint action, uint parameter, out int value, uint flags);
[System.Runtime.InteropServices.DllImport("user32.dll", EntryPoint="SystemParametersInfoW", SetLastError=true)]
private static extern bool Write(uint action, uint parameter, System.IntPtr value, uint flags);
[System.Runtime.InteropServices.DllImport("user32.dll", EntryPoint="SystemParametersInfoW", SetLastError=true)]
private static extern bool Sticky(uint action, uint parameter, ref StickyKeys value, uint flags);
[System.Runtime.InteropServices.DllImport("user32.dll", CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
private static extern System.IntPtr SendMessageTimeout(System.IntPtr hwnd, uint message,
    System.UIntPtr wparam, string lparam, uint flags, uint timeout, out System.UIntPtr result);
private static void Check(bool success) {
    if (!success) throw new System.ComponentModel.Win32Exception(System.Runtime.InteropServices.Marshal.GetLastWin32Error());
}
public static bool WindowArrangingEnabled() {
    int value; Check(Read(0x0082, 0, out value, 0)); return value != 0;
}
public static void EnableWindowArranging() {
    Check(Write(0x0083, 1, System.IntPtr.Zero, 3));
}
public static uint StickyFlags() {
    var value = new StickyKeys { Size = 8 };
    Check(Sticky(0x003A, value.Size, ref value, 0)); return value.Flags;
}
public static void DisableStickyShortcut() {
    // Clear only SKF_HOTKEYACTIVE; retain the enabled/accessibility and other flags.
    var value = new StickyKeys { Size = 8, Flags = StickyFlags() & ~4u };
    Check(Sticky(0x003B, value.Size, ref value, 3));
}
public static void Notify() {
    System.UIntPtr result;
    foreach (var area in new [] { "ImmersiveColorSet", "TraySettings" }) {
        SendMessageTimeout(new System.IntPtr(0xffff), 0x001a, System.UIntPtr.Zero, area, 2, 500, out result);
    }
}
'@
    }
} elseif ($Context -eq 'UserPolicy') {
    # WinGet elevates this resource as the same account; ordinary HKCU preferences stay unelevated.
    # Existing user policy keys can be administrator-owned. Do not change their ownership or ACLs.
    $rows = @(,@('HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'DisableSearchBoxSuggestions', 1))
} else {
    $rows = @(
        # Keep the activity feed available for clipboard history, but stop publishing/uploading.
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'EnableActivityFeed', 1)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'PublishUserActivities', 0)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\System', 'UploadUserActivities', 0)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\Device Metadata', 'PreventDeviceMetadataFromNetwork', 1)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\FindMyDevice', 'AllowFindMyDevice', 0)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization', 'AllowInputPersonalization', 0)
        ,@('HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem', 'LongPathsEnabled', 1)
        ,@('HKLM:\SOFTWARE\Policies\WindowsNotepad', 'DisableAIFeatures', 1)
        # Diagnostic data off is supported on Enterprise/Education; Pro/Home retain required data.
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection', 'AllowTelemetry', $(if ($version.EditionID -match 'Enterprise|Education') { 0 } else { 1 }))
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization', 'DODownloadMode', 0)
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR', 'AllowGameDVR', 0)
        # Device policy also removes the taskbar entry without writing protected TaskbarDa.
        ,@('HKLM:\SOFTWARE\Policies\Microsoft\Dsh', 'AllowNewsAndInterests', 0)
    )
    if ($build -gt 26100 -or ($build -eq 26100 -and [int]$version.UBR -ge 3915)) {
        $rows += ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI', 'DisableAIDataAnalysis', 1)
    } else { $unsupported += 'The Recall snapshot policy is unsupported on this Windows build; component inventory reports removal separately.' }
    $windowsAiPolicy = Join-Path $env:SystemRoot 'PolicyDefinitions\WindowsCopilot.admx'
    if ($version.EditionID -match '^(Professional|Enterprise|Education|IoTEnterprise)' -and
        (Test-Path -LiteralPath $windowsAiPolicy) -and
        (Select-String -LiteralPath $windowsAiPolicy -SimpleMatch 'name="DisableClickToDo"' -Quiet)) {
        $rows += ,@('HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI', 'DisableClickToDo', 1)
    } else { $unsupported += 'The Click to Do policy is unavailable on this Windows build or edition.' }
    # https://learn.microsoft.com/windows/client-management/mdm/policy-csp-windowsai
    $paintSupported = $version.EditionID -match '^(Professional|Enterprise|Education|IoTEnterprise)' -and (
        $build -gt 26100 -or ($build -eq 26100 -and [int]$version.UBR -ge 3360) -or
        ($build -in @(22621, 22631) -and [int]$version.UBR -ge 4870))
    if ($paintSupported) {
        foreach ($name in @('DisableCocreator', 'DisableGenerativeFill', 'DisableImageCreator')) {
            $rows += ,@('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Paint', $name, 1)
        }
    } else { $unsupported += 'The documented Paint AI policies are not supported on this build/edition.' }
}
$settings = @($rows | ForEach-Object { @{ Path=$_[0]; Name=$_[1]; Value=$_[2]; Kind='DWord' } })
function Get-SelectedState {
    $state = @{ Settings=@($settings | ForEach-Object { @{ Path=$_.Path; Name=$_.Name; Matches=[bool](Test-RegistrySetting $_) } }); Unsupported=$unsupported }
    if ($Context -eq 'User') {
        $state.WindowArrangingEnabled = [Dotfiles.SelectedPreferences]::WindowArrangingEnabled()
        $state.StickyShortcutDisabled = ([Dotfiles.SelectedPreferences]::StickyFlags() -band 4) -eq 0
    }
    $state
}
function Test-SelectedState($State) {
    if (@($State.Settings | Where-Object { -not $_.Matches }).Count) { return $false }
    if ($Context -eq 'User') { return $State.WindowArrangingEnabled -and $State.StickyShortcutDisabled }
    $true
}
foreach ($message in $unsupported) { Write-Warning $message }
switch ($Operation) {
    Get { Get-SelectedState }
    Test { Test-SelectedState (Get-SelectedState) }
    Set {
        $failures = [Collections.Generic.List[string]]::new()
        foreach ($setting in $settings) {
            try { Set-RegistrySetting $setting }
            catch { $failures.Add("$($setting.Path)\$($setting.Name): $($_.Exception.Message)") }
        }
        try {
            if ($Context -eq 'User') {
                if (-not [Dotfiles.SelectedPreferences]::WindowArrangingEnabled()) { [Dotfiles.SelectedPreferences]::EnableWindowArranging() }
                if ([Dotfiles.SelectedPreferences]::StickyFlags() -band 4) { [Dotfiles.SelectedPreferences]::DisableStickyShortcut() }
                [Dotfiles.SelectedPreferences]::Notify()
            }
            if (-not (Test-SelectedState (Get-SelectedState))) { throw 'Selected preferences did not converge; inspect Operation Get.' }
        } catch { $failures.Add($_.Exception.Message) }
        if ($failures.Count) { throw "Some selected preferences could not be applied. $($failures -join ' ')" }
    }
}
