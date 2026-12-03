<#
.SYNOPSIS
    Rebuilds all DelphiGoogleMap packages for one or more Delphi versions.

.DESCRIPTION
    For each version and each requested platform, in this order:
    - the run-time package DelphiGoogleMap;
    - the design-time package dclDelphiGoogleMap, which requires it.
    Each through BuildPackages.ps1. At the end prints a summary table with
    the result of each (version, package, platform) combination, and stops
    at nothing: a failure is reported in the table, not by skipping the rest.

    A version that is not installed under BDSRoot is reported as SKIP.
    The design-time package is built for Win64 only on D12 and later: before
    D12 the IDE is 32-bit and loads only Win32 design-time BPLs, so those
    combinations are reported as SKIP too.

    The BPLs go to the BPL folder of each Delphi version: close the IDE that
    has the packages loaded (32 or 64 bit) before building them, otherwise
    the BPL cannot be written (error F2039).

    The BuildAllPackages<Version>.ps1 scripts call this one with their
    version.

.PARAMETER DelphiVersion
    One or more versions (D10.4, D11, D12, D13), or "All" (default) for every
    one of them.

.PARAMETER BDSRoot
    Root folder of RAD Studio installations (default: C:\BDS\Studio).

.PARAMETER Platform
    Target platform: Win32, Win64 or Both (default: Both).

.PARAMETER Config
    Build configuration: Debug or Release (default: Release).

.PARAMETER Target
    MSBuild target: Build, Clean or Rebuild (default: Rebuild).

.EXAMPLE
    .\BuildAllPackages.ps1
    # Rebuilds every package of every installed version, Win32 + Win64, Release.

.EXAMPLE
    .\BuildAllPackages.ps1 -DelphiVersion D13 -Platform Win32 -Target Build
    # Builds (incremental) the D13 packages, only Win32.
#>
param(
    [string[]]$DelphiVersion = @("All"),

    [string]$BDSRoot = "C:\BDS\Studio",

    [ValidateSet("Win32", "Win64", "Both")]
    [string]$Platform = "Both",

    [ValidateSet("Debug", "Release")]
    [string]$Config = "Release",

    [ValidateSet("Build", "Clean", "Rebuild")]
    [string]$Target = "Rebuild"
)

# --- Explorer pause: when started from Explorer the window stays open at the end, so the errors can be read ---
if (-not $global:ExplorerPauseRegistered) {
    $global:ExplorerPauseRegistered = $true
    try {
        $ppid = (Get-CimInstance Win32_Process -Filter "ProcessId=$PID").ParentProcessId
        if ((Get-Process -Id $ppid -ErrorAction Stop).ProcessName -eq 'explorer') {
            Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action {
                Write-Host ''
                Write-Host 'Press Enter to close...'
                [void](Read-Host)
            } | Out-Null
        }
    } catch { }
}


$ErrorActionPreference = "Stop"

$ScriptDir = $PSScriptRoot
$BuildScript = Join-Path $ScriptDir "BuildPackages.ps1"
if (-not (Test-Path $BuildScript)) {
    Write-Error "Build script not found: $BuildScript"
    exit 1
}

$AllVersions = @("D10.4", "D11", "D12", "D13")
$bdsVersionMap = @{ "D10.4" = "21.0"; "D11" = "22.0"; "D12" = "23.0"; "D13" = "37.0" }
# "D12,D13" arrives as one string through powershell -File: split it here
$DelphiVersion = @($DelphiVersion | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($DelphiVersion -contains "All") { $Versions = $AllVersions } else { $Versions = $DelphiVersion }
foreach ($ver in $Versions) {
    if ($AllVersions -notcontains $ver) {
        Write-Error "Unknown Delphi version '$ver'. Use D10.4, D11, D12, D13 or All."
        exit 1
    }
}
if ($Platform -eq "Both") { $Platforms = @("Win32", "Win64") } else { $Platforms = @($Platform) }

# run-time first, design-time last
$Packages = @("DelphiGoogleMap.dproj", "dclDelphiGoogleMap.dproj")

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " BuildAllPackages $($Versions -join ', ')" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " Platforms: $($Platforms -join ', ')" -ForegroundColor White
Write-Host " Config:    $Config" -ForegroundColor White
Write-Host " Target:    $Target" -ForegroundColor White
Write-Host "============================================" -ForegroundColor Cyan

$Results = @()
$Failed = 0
$StartTime = Get-Date

function Add-Result($ver, $pkg, $plat, $status, $seconds) {
    $script:Results += [pscustomobject]@{
        Delphi   = $ver
        Package  = $pkg
        Platform = $plat
        Status   = $status
        Seconds  = $seconds
    }
}

foreach ($ver in $Versions) {
    if (-not (Test-Path (Join-Path $BDSRoot "$($bdsVersionMap[$ver])\bin\rsvars.bat"))) {
        Add-Result $ver "(all)" "-" "SKIP" 0
        continue
    }
    # 64-bit IDE (and Win64 design-time packages) from D12 on
    $win64DesignTime = @("D12", "D13") -contains $ver

    foreach ($plat in $Platforms) {
        foreach ($pkg in $Packages) {
            if (($pkg -like "dcl*") -and ($plat -eq "Win64") -and -not $win64DesignTime) {
                Add-Result $ver $pkg $plat "SKIP" 0
                continue
            }
            Write-Host ""
            Write-Host "############################################" -ForegroundColor Magenta
            Write-Host "  $ver / $pkg / $plat / $Config" -ForegroundColor Magenta
            Write-Host "############################################" -ForegroundColor Magenta
            $stepStart = Get-Date
            & $BuildScript -DelphiVersion $ver -BDSRoot $BDSRoot -Platform $plat -Config $Config -Project $pkg -Target $Target
            $exitCode = $LASTEXITCODE
            $seconds = [math]::Round(((Get-Date) - $stepStart).TotalSeconds, 1)
            if ($exitCode -eq 0) { $status = "OK" } else { $status = "FAIL"; $Failed++ }
            Add-Result $ver $pkg $plat $status $seconds
        }
    }
}

$totalDuration = (Get-Date) - $StartTime
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host " SUMMARY [$($Versions -join ', ')]" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
$Results | Format-Table -AutoSize | Out-String | Write-Host
Write-Host ("Total elapsed: {0:N1} s" -f $totalDuration.TotalSeconds) -ForegroundColor White

$built = @($Results | Where-Object { $_.Status -ne "SKIP" }).Count
if ($Failed -gt 0) {
    Write-Host "$Failed of $built builds FAILED" -ForegroundColor Red
    exit 1
}
else {
    Write-Host "All $built builds SUCCEEDED" -ForegroundColor Green
    exit 0
}
