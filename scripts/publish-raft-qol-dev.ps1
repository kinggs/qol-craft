[CmdletBinding()]
param(
    [string]$RepoPath = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) "raft-qol"),
    [string]$RaftGame = "${env:ProgramFiles(x86)}\Steam\steamapps\common\Raft",
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Debug",
    [string]$GitHubRepo = "",
    [string]$Tag = "dev-latest",
    [switch]$SkipUpload
)

$ErrorActionPreference = "Stop"

$dotnet = (Get-Command dotnet -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
if (-not $dotnet) { $dotnet = "C:\Program Files\dotnet\dotnet.exe" }
$git = (Get-Command git -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
if (-not $git) { $git = "C:\Program Files\Git\cmd\git.exe" }
$gh = (Get-Command gh -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
if (-not $gh) { $gh = "C:\Program Files\GitHub CLI\gh.exe" }

$stageDir = Join-Path $RepoPath "src\bin\$Configuration\stage"
Write-Host "Building RaftQoL ($Configuration)..." -ForegroundColor Cyan
& $dotnet build (Join-Path $RepoPath "src") -c $Configuration -p:RaftGame="$RaftGame" -p:PluginDir="$stageDir"
if ($LASTEXITCODE -ne 0) { throw "dotnet build failed with exit code $LASTEXITCODE" }

$dll = Join-Path $stageDir "RaftQoL.dll"
$pdb = Join-Path $stageDir "RaftQoL.pdb"
if (-not (Test-Path $dll)) { throw "Expected built DLL at $dll" }

$pluginDir = Join-Path $RaftGame "BepInEx\plugins\RaftQoL"
$raftRunning = Get-Process -Name "Raft" -ErrorAction SilentlyContinue
if ($raftRunning) {
    Write-Host "Raft.exe is running - skipped local plugin overwrite. Close Raft and re-run (or copy from $stageDir) to load locally." -ForegroundColor Yellow
} else {
    New-Item -ItemType Directory -Path $pluginDir -Force | Out-Null
    Copy-Item $dll $pluginDir -Force
    if (Test-Path $pdb) { Copy-Item $pdb $pluginDir -Force }
    Write-Host "Deployed locally -> $pluginDir" -ForegroundColor Green
}

$branch = (& $git -C $RepoPath rev-parse --abbrev-ref HEAD).Trim()
$sha = (& $git -C $RepoPath rev-parse --short HEAD).Trim()
$dirty = if ((& $git -C $RepoPath status --porcelain)) { "-dirty" } else { "" }
$stamp = Get-Date -Format "yyyy-MM-dd HH:mm"
$versionLine = "$branch @ $sha$dirty ($stamp, $Configuration)"

$stage = Join-Path $env:TEMP "raft-qol-dev-stage"
$zip = Join-Path $env:TEMP "RaftQoL-dev.zip"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
if (Test-Path $zip) { Remove-Item $zip -Force }

New-Item -ItemType Directory -Path (Join-Path $stage "RaftQoL") | Out-Null
Copy-Item $dll (Join-Path $stage "RaftQoL\")
if (Test-Path $pdb) { Copy-Item $pdb (Join-Path $stage "RaftQoL\") }
$versionFile = Join-Path $stage "version.txt"
Set-Content -Path $versionFile -Value $versionLine -Encoding UTF8

Compress-Archive -Path (Join-Path $stage "RaftQoL"), $versionFile -DestinationPath $zip -Force
Write-Host "Packaged $zip ($versionLine)" -ForegroundColor Green

if ($SkipUpload) {
    Write-Host "SkipUpload set; not uploading to GitHub." -ForegroundColor Yellow
    return
}

if (-not $GitHubRepo) {
    $originUrl = (& $git -C $RepoPath remote get-url origin).Trim()
    if ($originUrl -match 'github\.com[:/]([^/]+/[^/.]+?)(?:\.git)?$') {
        $GitHubRepo = $Matches[1]
    } else {
        throw "Could not infer GitHubRepo from origin remote '$originUrl'. Pass -GitHubRepo owner/repo."
    }
}

$notes = "Rolling dev build for co-op testing.`n`nCurrent build: ``$versionLine``"

$prevPref = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& $gh release view $Tag --repo $GitHubRepo 2>&1 | Out-Null
$releaseExists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = $prevPref

if (-not $releaseExists) {
    Write-Host "Creating prerelease '$Tag' on $GitHubRepo..." -ForegroundColor Cyan
    & $gh release create $Tag $zip $versionFile `
        --repo $GitHubRepo `
        --prerelease `
        --title "Co-op Dev Build (rolling)" `
        --notes $notes
} else {
    Write-Host "Updating prerelease '$Tag' on $GitHubRepo..." -ForegroundColor Cyan
    & $gh release upload $Tag $zip $versionFile --repo $GitHubRepo --clobber
    if ($LASTEXITCODE -ne 0) { throw "gh release upload failed with exit code $LASTEXITCODE" }
    & $gh release edit $Tag --repo $GitHubRepo --notes $notes
}
if ($LASTEXITCODE -ne 0) { throw "gh release upload failed with exit code $LASTEXITCODE" }

Write-Host "Published $versionLine -> https://github.com/$GitHubRepo/releases/tag/$Tag" -ForegroundColor Green
