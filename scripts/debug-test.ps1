<#
.SYNOPSIS
    VIbedeck local debugging and testing helper for Android debug APKs and the /website portal.

.EXAMPLE
    .\scripts\debug-test.ps1 -Action status
    .\scripts\debug-test.ps1 -Action install -Abi universal
    .\scripts\debug-test.ps1 -Action logcat
    .\scripts\debug-test.ps1 -Action website -Port 8080
    .\scripts\debug-test.ps1 -Action selfcheck
#>
[CmdletBinding()]
param(
    [ValidateSet("status", "install", "launch", "logcat", "website", "selfcheck")]
    [string]$Action = "status",

    [ValidateSet("universal", "arm64-v8a", "armeabi-v7a", "x86", "x86_64")]
    [string]$Abi = "universal",

    [string]$ApkPath = "",
    [string]$PackageId = "com.vibedeck.app.debug",
    [string]$DeviceSerial = "",
    [int]$Port = 8080,
    [switch]$ClearLogcat
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$ApkDir = Join-Path $RepoRoot "app\build\outputs\apk\github\debug"
$WebsiteDir = Join-Path $RepoRoot "website"
$LogDir = Join-Path $RepoRoot "build\debug-logs"

function Resolve-AdbPath {
    $candidates = @()
    if ($env:ANDROID_HOME) {
        $candidates += (Join-Path $env:ANDROID_HOME "platform-tools\adb.exe")
    }
    if ($env:LOCALAPPDATA) {
        $candidates += (Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe")
    }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) {
        $candidates += $cmd.Source
    }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }
    return $null
}

function Invoke-Adb {
    param(
        [Parameter(Mandatory = $true)][string]$AdbExe,
        [Parameter(Mandatory = $true)][string[]]$ArgsList
    )
    $allArgs = @()
    if ($DeviceSerial) {
        $allArgs += @("-s", $DeviceSerial)
    }
    $allArgs += $ArgsList
    & $AdbExe @allArgs
    if ($LASTEXITCODE -ne 0) {
        throw "adb failed (exit $LASTEXITCODE): $($allArgs -join ' ')"
    }
}

function Resolve-TargetApk {
    if ($ApkPath) {
        $resolved = [System.IO.Path]::GetFullPath($ApkPath)
        if (-not (Test-Path $resolved)) {
            throw "APK not found at $resolved"
        }
        return $resolved
    }
    $defaultApk = Join-Path $ApkDir "app-github-$Abi-debug.apk"
    if (-not (Test-Path $defaultApk)) {
        throw "Expected APK not found: $defaultApk. Run .\gradlew.bat :app:assembleGithubDebug first."
    }
    return $defaultApk
}

function Get-WebsiteAssetCheck {
    $indexHtml = Join-Path $WebsiteDir "index.html"
    if (-not (Test-Path $indexHtml)) {
        throw "Website entrypoint missing: $indexHtml"
    }
    $raw = Get-Content $indexHtml -Raw
    $refs = [regex]::Matches($raw, '(?:src|href)="(assets/[^"]+|styles\.css)"') |
        ForEach-Object { $_.Groups[1].Value } |
        Where-Object { $_ -ne "" } |
        Sort-Object -Unique
    $missing = @($refs | Where-Object { -not (Test-Path (Join-Path $WebsiteDir $_)) })
    return [pscustomobject]@{
        Count   = $refs.Count
        Missing = $missing
    }
}

function Get-MimeType {
    param([Parameter(Mandatory = $true)][string]$Path)
    switch ([System.IO.Path]::GetExtension($Path).ToLowerInvariant()) {
        ".html" { return "text/html; charset=utf-8" }
        ".css"  { return "text/css; charset=utf-8" }
        ".js"   { return "application/javascript; charset=utf-8" }
        ".svg"  { return "image/svg+xml" }
        ".png"  { return "image/png" }
        ".jpg"  { return "image/jpeg" }
        ".jpeg" { return "image/jpeg" }
        ".json" { return "application/json; charset=utf-8" }
        default { return "application/octet-stream" }
    }
}

function Show-Status {
    Write-Host "=== VIbedeck Debug Status ===" -ForegroundColor Yellow
    Write-Host "RepoRoot  : $RepoRoot"
    Write-Host "PackageId : $PackageId"

    if (Test-Path $ApkDir) {
        $apks = @(Get-ChildItem $ApkDir -Filter "*.apk")
        Write-Host "APKs ($($apks.Count)) in ${ApkDir}:"
        foreach ($f in $apks) {
            $mb = [math]::Round($f.Length / 1MB, 2)
            Write-Host "  - $($f.Name) ($mb MB)"
        }
    } else {
        Write-Host "APKs      : none built in $ApkDir"
    }

    $webCheck = Get-WebsiteAssetCheck
    Write-Host "Website   : $($webCheck.Count) assets checked in $WebsiteDir (missing: $($webCheck.Missing.Count))"

    $adb = Resolve-AdbPath
    if (-not $adb) {
        Write-Host "ADB       : not found (set ANDROID_HOME or add platform-tools to PATH)"
        return
    }
    Write-Host "ADB       : $adb"
    $devices = @(& $adb devices | Select-String -Pattern "\tdevice$")
    Write-Host "Devices   : $($devices.Count) connected"
    foreach ($d in $devices) {
        Write-Host "  - $($d.Line)"
    }
    if ($devices.Count -gt 0) {
        $pkgPath = (& $adb shell pm path $PackageId 2>$null)
        if ($pkgPath) {
            Write-Host "Installed : $PackageId ($pkgPath)"
        } else {
            Write-Host "Installed : $PackageId is not installed on device"
        }
    }
}

function Start-WebsiteServer {
    $check = Get-WebsiteAssetCheck
    if ($check.Missing.Count -gt 0) {
        throw "Missing website assets: $($check.Missing -join ', ')"
    }
    $rootFull = [System.IO.Path]::GetFullPath($WebsiteDir)
    if (-not $rootFull.EndsWith([System.IO.Path]::DirectorySeparatorChar)) {
        $rootFull += [System.IO.Path]::DirectorySeparatorChar
    }
    $listener = New-Object System.Net.HttpListener
    $prefix = "http://127.0.0.1:$Port/"
    $listener.Prefixes.Add($prefix)
    $listener.Start()
    Write-Host "Serving $WebsiteDir at $prefix (Ctrl+C to stop)" -ForegroundColor Yellow
    try {
        while ($listener.IsListening) {
            $ctx = $listener.GetContext()
            $reqPath = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
            if ([string]::IsNullOrWhiteSpace($reqPath)) {
                $reqPath = "index.html"
            }
            $rel = $reqPath.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
            $full = [System.IO.Path]::GetFullPath((Join-Path $rootFull $rel))
            if (-not $full.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
                $ctx.Response.StatusCode = 403
                $ctx.Response.Close()
                continue
            }
            if (-not (Test-Path $full -PathType Leaf)) {
                $ctx.Response.StatusCode = 404
                $ctx.Response.Close()
                continue
            }
            $bytes = [System.IO.File]::ReadAllBytes($full)
            $ctx.Response.ContentType = Get-MimeType -Path $full
            $ctx.Response.ContentLength64 = $bytes.Length
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
            $ctx.Response.OutputStream.Close()
        }
    } finally {
        $listener.Stop()
        $listener.Close()
    }
}

function Invoke-LogcatDebug {
    $adb = Resolve-AdbPath
    if (-not $adb) {
        throw "adb.exe not found. Set ANDROID_HOME or add platform-tools to PATH."
    }
    New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $logFile = Join-Path $LogDir "vibedeck-$stamp.log"
    $crashFile = Join-Path $LogDir "vibedeck-crash-$stamp.log"

    $crashArgs = @("logcat", "-b", "crash", "-d")
    if ($DeviceSerial) { $crashArgs = @("-s", $DeviceSerial) + $crashArgs }
    & $adb @crashArgs | Out-File -FilePath $crashFile -Encoding utf8
    Write-Host "Saved crash buffer -> $crashFile"

    if ($ClearLogcat) {
        Invoke-Adb -AdbExe $adb -ArgsList @("logcat", "-c")
    }

    $pidOut = $null
    $pidArgs = @("shell", "pidof", "-s", $PackageId)
    if ($DeviceSerial) { $pidArgs = @("-s", $DeviceSerial) + $pidArgs }
    $pidOut = (& $adb @pidArgs 2>$null | Out-String).Trim()

    Write-Host "Streaming logcat -> $logFile (Ctrl+C to stop)" -ForegroundColor Yellow
    if ($pidOut -match "^\d+$") {
        Write-Host "Filtering by PID $pidOut ($PackageId)"
        Invoke-Adb -AdbExe $adb -ArgsList @("logcat", "--pid=$pidOut", "-v", "time") | Tee-Object -FilePath $logFile
    } else {
        Write-Host "Process not running; filtering AndroidRuntime + app tags"
        Invoke-Adb -AdbExe $adb -ArgsList @("logcat", "-v", "time", "AndroidRuntime:E", "FATAL:E", "UpdateRepository:D", "ShareTogether:D", "*:W") |
            Tee-Object -FilePath $logFile
    }
}

function Invoke-SelfCheck {
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($PSCommandPath, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors.Count -gt 0) {
        throw "PowerShell syntax errors found: $($parseErrors -join '; ')"
    }
    $check = Get-WebsiteAssetCheck
    if ($check.Count -lt 15 -or $check.Missing.Count -ne 0) {
        throw "Website asset self-check failed (count=$($check.Count), missing=$($check.Missing -join ','))"
    }
    if ((Get-MimeType "index.html") -notmatch "text/html") { throw "MIME helper failed for .html" }
    if ((Get-MimeType "logo.svg") -ne "image/svg+xml") { throw "MIME helper failed for .svg" }
    Show-Status
    Write-Host "SELF-CHECK PASSED" -ForegroundColor Green
}

switch ($Action) {
    "status" {
        Show-Status
    }
    "install" {
        $adb = Resolve-AdbPath
        if (-not $adb) { throw "adb.exe not found." }
        $apk = Resolve-TargetApk
        Write-Host "Installing $apk ..."
        Invoke-Adb -AdbExe $adb -ArgsList @("install", "-r", $apk)
        Write-Host "Launching $PackageId ..."
        Invoke-Adb -AdbExe $adb -ArgsList @("shell", "monkey", "-p", $PackageId, "-c", "android.intent.category.LAUNCHER", "1")
    }
    "launch" {
        $adb = Resolve-AdbPath
        if (-not $adb) { throw "adb.exe not found." }
        Invoke-Adb -AdbExe $adb -ArgsList @("shell", "monkey", "-p", $PackageId, "-c", "android.intent.category.LAUNCHER", "1")
    }
    "logcat" {
        Invoke-LogcatDebug
    }
    "website" {
        Start-WebsiteServer
    }
    "selfcheck" {
        Invoke-SelfCheck
    }
}
