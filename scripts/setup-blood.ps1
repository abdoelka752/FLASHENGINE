#requires -Version 5.1
<#
FLASHENGINE - Blood language setup and diagnostic
Compatible with Windows PowerShell 5.1 and PowerShell 7.
Installs LLVM and Visual Studio C++ Build Tools when needed, installs pinned Blood version, then runs a smoke test.
Writes diagnostic reports into the repository's reports directory.
#>
[CmdletBinding()]
param([string]$BloodVersion = "0.0.30")

Set-StrictMode -Version 2.0
$ErrorActionPreference = "Stop"
$script:Log = New-Object System.Collections.Generic.List[string]
$script:Warnings = New-Object System.Collections.Generic.List[string]
$script:Failures = New-Object System.Collections.Generic.List[string]

function Write-Log {
    param([string]$Message, [ValidateSet("INFO","OK","WARN","ERROR")][string]$Level = "INFO")
    $line = "[{0}] {1}" -f $Level, $Message
    $script:Log.Add($line)
    switch ($Level) {
        "OK" { Write-Host $line -ForegroundColor Green }
        "WARN" { Write-Host $line -ForegroundColor Yellow }
        "ERROR" { Write-Host $line -ForegroundColor Red }
        default { Write-Host $line -ForegroundColor Cyan }
    }
}

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable("Path","Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path","User")
    $parts = @()
    if ($machinePath) { $parts += $machinePath }
    if ($userPath) { $parts += $userPath }
    $env:Path = $parts -join ";"
}

function Find-Executable {
    param([string]$Name, [string[]]$ExtraPaths = @())
    $command = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -ne $command) {
        if ($command.Source) { return $command.Source }
        if ($command.Definition) { return $command.Definition }
    }
    foreach ($candidate in $ExtraPaths) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) { return $candidate }
    }
    return $null
}

function Invoke-Native {
    param([string]$FilePath, [string[]]$Arguments = @(), [string]$Description = "Command")
    Write-Log ("Running: {0} {1}" -f $FilePath, ($Arguments -join " "))
    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $output = @(& $FilePath @Arguments 2>&1)
        $exitCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $oldPreference }
    foreach ($item in $output) {
        $line = [string]$item
        if (-not [string]::IsNullOrWhiteSpace($line)) {
            $script:Log.Add("    " + $line)
            Write-Host ("    " + $line)
        }
    }
    if ($null -eq $exitCode) { $exitCode = 0 }
    if ($exitCode -ne 0) { throw ("{0} failed with exit code {1}." -f $Description, $exitCode) }
}

function Get-VsWherePath {
    $pf86 = [Environment]::GetEnvironmentVariable("ProgramFiles(x86)")
    $candidates = @()
    if ($pf86) { $candidates += (Join-Path $pf86 "Microsoft Visual Studio\Installer\vswhere.exe") }
    if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles "Microsoft Visual Studio\Installer\vswhere.exe") }
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
    }
    return $null
}

function Get-VsInstallPath {
    $vswhere = Get-VsWherePath
    if (-not $vswhere) { return $null }
    $installPath = & $vswhere -latest -products "*" -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
    if ($LASTEXITCODE -eq 0 -and $installPath) { return ([string]$installPath).Trim() }
    return $null
}

function Get-MsvcCompiler {
    $direct = Find-Executable -Name "cl.exe"
    if ($direct) { return $direct }
    $installPath = Get-VsInstallPath
    if (-not $installPath) { return $null }
    $toolsRoot = Join-Path $installPath "VC\Tools\MSVC"
    if (Test-Path -LiteralPath $toolsRoot) {
        $versions = Get-ChildItem -LiteralPath $toolsRoot -Directory | Sort-Object Name -Descending
        foreach ($version in $versions) {
            $candidate = Join-Path $version.FullName "bin\Hostx64\x64\cl.exe"
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
        }
    }
    return $null
}

function Initialize-MsvcEnvironment {
    $installPath = Get-VsInstallPath
    if (-not $installPath) { throw "Visual Studio Build Tools with the x64 C++ tools could not be located after installation." }
    $vsDevCmd = Join-Path $installPath "Common7\Tools\VsDevCmd.bat"
    if (-not (Test-Path -LiteralPath $vsDevCmd -PathType Leaf)) { throw "VsDevCmd.bat was not found in the Visual Studio installation." }

    Write-Log "Loading the Visual Studio x64 native build environment..."
    $command = 'call "' + $vsDevCmd + '" -no_logo -arch=x64 -host_arch=x64 && set'
    $environmentOutput = @(& $env:ComSpec /d /s /c $command 2>&1)
    $cmdExit = $LASTEXITCODE
    if ($cmdExit -ne 0) { throw "VsDevCmd.bat failed with exit code $cmdExit." }

    foreach ($lineObject in $environmentOutput) {
        $line = [string]$lineObject
        $separator = $line.IndexOf("=")
        if ($separator -gt 0) {
            $name = $line.Substring(0, $separator)
            $value = $line.Substring($separator + 1)
            if ($name -match "^[A-Za-z_][A-Za-z0-9_]*$") {
                [Environment]::SetEnvironmentVariable($name, $value, "Process")
            }
        }
    }

    foreach ($library in @("msvcrt.lib", "vcruntime.lib", "legacy_stdio_definitions.lib")) {
        $found = $false
        foreach ($directory in ($env:LIB -split ";")) {
            if ($directory -and (Test-Path -LiteralPath (Join-Path $directory $library) -PathType Leaf)) {
                $found = $true
                break
            }
        }
        if (-not $found) { throw ("Required MSVC library was not found in LIB paths: " + $library) }
        Write-Log ("MSVC library found: " + $library) "OK"
    }
}

function Test-Clang {
    param([string]$Path)
    if (-not $Path) { return $false }
    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $output = @(& $Path --version 2>&1)
    }
    finally { $ErrorActionPreference = $oldPreference }
    $versionText = $output -join [Environment]::NewLine
    $script:Log.Add("clang --version:" + [Environment]::NewLine + $versionText)
    if ($versionText -match "clang version\s+(\d+)") { return ([int]$Matches[1] -ge 16) }
    return $false
}

function Save-Report {
    param([string]$Path)
    $script:Log.Add("")
    $script:Log.Add("========== SUMMARY ==========")
    $script:Log.Add("Requested Blood version: " + $BloodVersion)
    $script:Log.Add("Warnings: " + $script:Warnings.Count)
    foreach ($warning in $script:Warnings) { $script:Log.Add("WARNING: " + $warning) }
    $script:Log.Add("Failures: " + $script:Failures.Count)
    foreach ($failure in $script:Failures) { $script:Log.Add("FAILURE: " + $failure) }
    $script:Log.Add("Finished: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
    [System.IO.File]::WriteAllLines($Path, [string[]]$script:Log, [System.Text.Encoding]::UTF8)
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot "AGENTS.md"))) {
    $projectRoot = (Get-Location).Path
}
$reportsDirectory = Join-Path $projectRoot "reports"
New-Item -ItemType Directory -Path $reportsDirectory -Force | Out-Null
$reportPath = Join-Path $reportsDirectory ("Blood-Setup-Report-{0}.txt" -f $stamp)
$workRoot = Join-Path $env:LOCALAPPDATA "Blood-Setup"
New-Item -ItemType Directory -Path $workRoot -Force | Out-Null

Write-Host ""
Write-Host "========== BLOOD SETUP ==========" -ForegroundColor Cyan
Write-Log ("PowerShell version: {0} ({1})" -f $PSVersionTable.PSVersion, $PSVersionTable.PSEdition)
Write-Log ("Windows: {0}" -f [Environment]::OSVersion.VersionString)
Write-Log ("64-bit operating system: {0}" -f [Environment]::Is64BitOperatingSystem)
Write-Log ("Process architecture: {0}" -f $env:PROCESSOR_ARCHITECTURE)

try {
    if (-not [Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -notmatch "AMD64|x86_64") {
        throw "This installer targets 64-bit Intel/AMD Windows only."
    }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }
    catch { Write-Log ("Could not explicitly enable TLS 1.2: " + $_.Exception.Message) "WARN" }

    Refresh-ProcessPath
    $pf86 = [Environment]::GetEnvironmentVariable("ProgramFiles(x86)")
    $llvmBin = Join-Path $env:ProgramFiles "LLVM\bin"
    $clangCandidates = @((Join-Path $llvmBin "clang.exe"))
    $lldCandidates = @((Join-Path $llvmBin "lld-link.exe"))
    if ($pf86) {
        $clangCandidates += (Join-Path $pf86 "LLVM\bin\clang.exe")
        $lldCandidates += (Join-Path $pf86 "LLVM\bin\lld-link.exe")
    }
    $clang = Find-Executable -Name "clang.exe" -ExtraPaths $clangCandidates
    $lld = Find-Executable -Name "lld-link.exe" -ExtraPaths $lldCandidates
    $clangOk = Test-Clang -Path $clang

    if (-not $clangOk -or -not $lld) {
        $winget = Find-Executable -Name "winget.exe"
        if (-not $winget) { throw "LLVM tools are missing and winget.exe was not found. Install or update Microsoft App Installer, then run this script again." }
        Write-Log "Installing LLVM using Windows Package Manager (winget)..."
        Invoke-Native -FilePath $winget -Arguments @("install","--id","LLVM.LLVM","--exact","--accept-package-agreements","--accept-source-agreements") -Description "LLVM installation"
        Refresh-ProcessPath
        $clang = Find-Executable -Name "clang.exe" -ExtraPaths $clangCandidates
        $lld = Find-Executable -Name "lld-link.exe" -ExtraPaths $lldCandidates
        $clangOk = Test-Clang -Path $clang
    }
    if (-not $clangOk) { throw "Clang version 16 or newer was not detected after the LLVM installation attempt." }
    if (-not $lld) { throw "lld-link.exe was not detected after the LLVM installation attempt." }
    Write-Log ("Clang found: " + $clang) "OK"
    Write-Log ("Linker found: " + $lld) "OK"

    $msvc = Get-MsvcCompiler
    if (-not $msvc) {
        $winget = Find-Executable -Name "winget.exe"
        if (-not $winget) {
            throw "MSVC C++ x64 tools are missing and winget.exe was not found. Install Microsoft Visual Studio Build Tools 2022 with the Desktop development with C++ workload, then rerun this script."
        }
        Write-Log "Installing Visual Studio 2022 Build Tools with the C++ x64 workload and recommended Windows SDK..."
        Invoke-Native -FilePath $winget -Arguments @(
            "install",
            "--id", "Microsoft.VisualStudio.2022.BuildTools",
            "--exact",
            "--accept-package-agreements",
            "--accept-source-agreements",
            "--override", "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
        ) -Description "Visual Studio Build Tools installation"
        Refresh-ProcessPath
        $msvc = Get-MsvcCompiler
    }
    if (-not $msvc) { throw "MSVC C++ x64 tools were not detected after the Visual Studio Build Tools installation." }
    Write-Log ("MSVC compiler found: " + $msvc) "OK"
    Initialize-MsvcEnvironment

    # Detect an installed Windows SDK without changing system-wide settings.
    $sdkFound = $false
    $sdkRegistryRoots = @(
        "HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots",
        "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots"
    )
    foreach ($registryPath in $sdkRegistryRoots) {
        if (Test-Path -LiteralPath $registryPath) {
            $sdkProperties = Get-ItemProperty -LiteralPath $registryPath -ErrorAction SilentlyContinue
            if ($sdkProperties -and ($sdkProperties.KitsRoot10 -or $sdkProperties.KitsRoot81)) {
                $sdkFound = $true
                break
            }
        }
    }
    if ($sdkFound) {
        Write-Log "Windows SDK registry entry detected." "OK"
    }
    else {
        $sdkWarning = "Windows 10/11 SDK was not detected in the standard registry locations. Some Windows-targeted builds may require installing a Windows SDK through Visual Studio Installer."
        $script:Warnings.Add($sdkWarning)
        Write-Log $sdkWarning "WARN"
    }

    $installerPath = Join-Path $workRoot "blood-install-official.ps1"
    $installerUrl = "https://raw.githubusercontent.com/anomalyco/blood/HEAD/tools/install/install.ps1"
    Write-Log "Downloading official Blood installer..."
    Invoke-WebRequest -Uri $installerUrl -OutFile $installerPath -UseBasicParsing
    if (-not (Test-Path -LiteralPath $installerPath -PathType Leaf)) { throw "The official Blood installer file was not downloaded." }
    $installerContent = Get-Content -LiteralPath $installerPath -Raw
    if ($installerContent -notmatch "anomalyco/blood") {
        throw "Downloaded installer did not contain the expected official Blood project reference. It will not be executed."
    }

    Write-Log ("Running official Blood installer for version " + $BloodVersion + "...")
    & $installerPath -Version $BloodVersion
    Refresh-ProcessPath

    $bloodCandidates = @((Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"))
    $blood = Find-Executable -Name "blood.exe" -ExtraPaths $bloodCandidates
    if (-not $blood) { throw "Blood executable was not found after installation. Open a new PowerShell window and rerun this script." }
    Write-Log ("Blood executable: " + $blood) "OK"

    $oldPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $versionOutput = @(& $blood --version 2>&1)
        $versionExit = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $oldPreference }
    foreach ($line in $versionOutput) { $script:Log.Add("blood --version: " + [string]$line) }
    if ($versionExit -ne 0) { throw "blood --version failed with exit code $versionExit." }
    Write-Log ("Blood version check passed: " + ($versionOutput -join " ")) "OK"

    $testRoot = Join-Path $workRoot ("smoke-test-" + $stamp)
    New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
    Push-Location $testRoot
    try {
        Invoke-Native -FilePath $blood -Arguments @("new","hello") -Description "blood new hello"
        $projectPath = Join-Path $testRoot "hello"
        if (-not (Test-Path -LiteralPath $projectPath -PathType Container)) { throw "The Blood CLI did not create the expected hello project folder." }
        Push-Location $projectPath
        try {
            Invoke-Native -FilePath $blood -Arguments @("test") -Description "blood test"
            Invoke-Native -FilePath $blood -Arguments @("build","hello.main","-o","hello.exe") -Description "blood build hello.main"
            $helloExe = Join-Path $projectPath "hello.exe"
            if (-not (Test-Path -LiteralPath $helloExe -PathType Leaf)) { throw "Build command completed but hello.exe was not created." }
            Invoke-Native -FilePath $helloExe -Arguments @() -Description "hello.exe execution"
        }
        finally { Pop-Location }
    }
    finally { Pop-Location }
    Write-Log "Blood install and hello-world smoke test completed successfully." "OK"
}
catch {
    $failureText = $_.Exception.Message
    $script:Failures.Add($failureText)
    Write-Log $failureText "ERROR"
    $script:Log.Add("FULL ERROR:")
    $script:Log.Add(($_ | Out-String))
}

try {
    Save-Report -Path $reportPath
    Write-Host ""
    Write-Host ("Diagnostic report: " + $reportPath) -ForegroundColor Cyan
}
catch { Write-Host ("Could not write report: " + $_.Exception.Message) -ForegroundColor Red }

Write-Host ""
if ($script:Failures.Count -eq 0) { Write-Host "DONE: no blocking errors were detected." -ForegroundColor Green }
else { Write-Host "DONE WITH ERRORS: send the Blood-Setup-Report TXT file." -ForegroundColor Yellow }
Write-Host "Smoke-test files and logs are retained under:"
Write-Host $workRoot
