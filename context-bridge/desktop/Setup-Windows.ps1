param(
    [switch]$BuildInstaller
)
$ErrorActionPreference = 'Stop'

function Write-Step($message) { Write-Host "`n==> $message" -ForegroundColor Cyan }
function Invoke-Npm($npmPath, $argsList, $workingDirectory) {
    $p = Start-Process -FilePath $npmPath -ArgumentList $argsList -WorkingDirectory $workingDirectory -Wait -PassThru -NoNewWindow
    if ($p.ExitCode -ne 0) { throw "Command failed: npm $($argsList -join ' ') (exit $($p.ExitCode))" }
}

$SourceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallRoot = Join-Path $env:LOCALAPPDATA 'Programs\Context Bridge'
$RuntimeRoot = Join-Path $env:LOCALAPPDATA 'ContextBridge\runtime'

Write-Host 'Context Bridge Desktop setup (Windows)' -ForegroundColor Green
Write-Host 'This installs a private Node.js 22 runtime and app dependencies for your Windows user.'
Write-Host 'It does not require administrator rights and does not delete saved Context Bridge data.'

Write-Step 'Preparing the application folder'
New-Item -ItemType Directory -Force -Path $InstallRoot, $RuntimeRoot | Out-Null
# Preserve user data outside the installation directory. Copy only app source files.
Get-ChildItem -LiteralPath $SourceRoot -Force | Where-Object { $_.Name -notin @('node_modules', 'release', '.git') } | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $InstallRoot -Recurse -Force
}

Write-Step 'Checking the private Node.js runtime'
$NodeVersion = $null
$NodeHome = $null
if (Test-Path (Join-Path $RuntimeRoot 'current\node.exe')) {
    $NodeHome = Join-Path $RuntimeRoot 'current'
    $NodeVersion = (& (Join-Path $NodeHome 'node.exe') -p "process.versions.node").Trim()
}
if (-not $NodeVersion -or ([version]$NodeVersion -lt [version]'22.12.0')) {
    $arch = if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString() -eq 'Arm64') { 'arm64' } else { 'x64' }
    Write-Host 'Downloading the latest Node.js 22 runtime from nodejs.org...'
    $releases = Invoke-RestMethod -Uri 'https://nodejs.org/dist/index.json' -TimeoutSec 60
    $release = $releases | Where-Object { $_.version -match '^v22\.' } | Select-Object -First 1
    if (-not $release) { throw 'Could not find a Node.js 22 release on nodejs.org.' }
    $version = $release.version
    $archiveName = "node-$version-win-$arch.zip"
    $archivePath = Join-Path $env:TEMP $archiveName
    $downloadUrl = "https://nodejs.org/dist/$version/$archiveName"
    Invoke-WebRequest -Uri $downloadUrl -OutFile $archivePath -TimeoutSec 180
    $extractPath = Join-Path $RuntimeRoot "node-$version-win-$arch"
    if (Test-Path $extractPath) { Remove-Item $extractPath -Recurse -Force }
    Expand-Archive -LiteralPath $archivePath -DestinationPath $RuntimeRoot -Force
    $NodeHome = Join-Path $RuntimeRoot "node-$version-win-$arch"
    if (-not (Test-Path (Join-Path $NodeHome 'node.exe'))) { throw 'Node.js archive extraction did not produce node.exe.' }
    $current = Join-Path $RuntimeRoot 'current'
    if (Test-Path $current) { Remove-Item $current -Recurse -Force }
    New-Item -ItemType Junction -Path $current -Target $NodeHome | Out-Null
    $NodeHome = $current
}
$NodeExe = Join-Path $NodeHome 'node.exe'
$NpmCmd = Join-Path $NodeHome 'npm.cmd'
$env:PATH = "$NodeHome;$env:PATH"
$actualNode = (& $NodeExe -p "process.versions.node").Trim()
if ([version]$actualNode -lt [version]'22.12.0') { throw "Node.js 22.12 or newer is required. Found $actualNode." }
Write-Host "Using Node.js $actualNode"

Write-Step 'Installing application dependencies (requires internet)'
Invoke-Npm $NpmCmd @('install', '--no-audit', '--no-fund') $InstallRoot

if ($BuildInstaller) {
    Write-Step 'Building the Windows installer and portable executable'
    Invoke-Npm $NpmCmd @('run', 'build:win') $InstallRoot
    Write-Host "`nBuild complete. Installer files are in: $(Join-Path $InstallRoot 'release')" -ForegroundColor Green
    exit 0
}

Write-Step 'Creating a desktop shortcut'
$desktop = [Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktop 'Context Bridge.lnk'
$cmdPath = Join-Path $env:SystemRoot 'System32\cmd.exe'
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcutPath)
$shortcut.TargetPath = $cmdPath
$shortcut.Arguments = ('/c ""{0}" start"' -f $NpmCmd)
$shortcut.WorkingDirectory = $InstallRoot
$electronExe = Join-Path $InstallRoot 'node_modules\electron\dist\electron.exe'
if (Test-Path $electronExe) { $shortcut.IconLocation = "$electronExe,0" }
$shortcut.Description = 'Launch Context Bridge Desktop'
$shortcut.Save()

Write-Host "`nSetup complete. A 'Context Bridge' shortcut is on your desktop." -ForegroundColor Green
Write-Host 'Launching Context Bridge now. Close the app normally when finished.'
Push-Location $InstallRoot
try { & $NpmCmd start } finally { Pop-Location }
