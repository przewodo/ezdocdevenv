<#
.SYNOPSIS
    Sync audience-management-web source into dev\audience-management-web\data and rebuild/update the Docker containers.

.DESCRIPTION
    Steps:
      1. Mirrors the web repository into .\data (per top-level item).
         - Files/folders in .\data that do NOT exist in the repository are preserved
           (e.g. uploads, local .env files, etc.).
         - Inside mirrored folders, removed source files are removed from .\data
           (mirror), except protected names: node_modules, .next, .git, uploads, storage, ...
         - Build artifacts (node_modules, .next) are not copied: the Dockerfile builds them.
      2. Runs "docker compose up -d --build" in the script directory
         (rebuilds the web image with API_BASE_URL=/api-proxy and recreates web + gateway).

.PARAMETER RepoPath
    Path to the audience-management-web repository. Default: <script dir>\..\..\audience-management-web

.PARAMETER SkipDocker
    Only sync the files; do not run docker compose.

.EXAMPLE
    .\update.ps1
#>
[CmdletBinding()]
param(
    [string]$RepoPath = (Join-Path $PSScriptRoot '..\..\audience-management-web'),
    [switch]$SkipDocker
)

$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$dataDir   = Join-Path $scriptDir 'data'

# Names never copied from the repo and never deleted inside mirrored folders.
$protectedDirNames = @(
    'node_modules', '.next', '.git', '.turbo', '.vercel', 'out', 'coverage', 'build', 'dist',
    'uploads', 'storage'
)
$protectedFilePatterns = @('.DS_Store', 'Thumbs.db', '*.log')

# Remembers which top-level items were synced from the repo on the previous run,
# so items deleted from the repository can be removed from .\data too.
$manifestPath = Join-Path $scriptDir '.update-manifest.json'

function Write-Step([string]$message) {
    Write-Host "[update-web] $message" -ForegroundColor Cyan
}

function Resolve-WorkDirectory([string]$path, [string]$label) {
    if (-not (Test-Path -LiteralPath $path)) {
        throw "$label not found: $path"
    }
    return (Resolve-Path -LiteralPath $path).Path
}

$repoDir = Resolve-WorkDirectory $RepoPath 'Repository path'

$pkgJson = Join-Path $repoDir 'package.json'
$dockerFile = Join-Path $repoDir 'Dockerfile'
if (-not (Test-Path -LiteralPath $pkgJson)) { throw "package.json not found in ${repoDir}" }
if (-not (Test-Path -LiteralPath $dockerFile)) { throw "Dockerfile not found in ${repoDir}" }

if (-not (Test-Path -LiteralPath $dataDir)) {
    New-Item -ItemType Directory -Path $dataDir | Out-Null
}

$previousTopLevel = @()
if (Test-Path -LiteralPath $manifestPath) {
    try {
        $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
        # Windows PowerShell 5.1 hands a top-level JSON array back as a single
        # object (no enumeration), so "@(...)" would keep the whole array as ONE
        # element and foreach/Join-Path would receive an array of names instead
        # of a single name. Flatten to plain strings, and also accept a lone
        # JSON string (what ConvertTo-Json writes for a single-item array).
        $names = @()
        foreach ($entry in @($manifest)) {
            if ($entry -is [string]) {
                $names += [string]$entry
            }
            elseif ($null -ne $entry) {
                foreach ($inner in $entry) {
                    if ($inner -is [string]) { $names += [string]$inner }
                }
            }
        }
        $previousTopLevel = @($names)
    }
    catch {
        $previousTopLevel = @()
    }
}

Write-Step "Mirroring $repoDir -> $dataDir"

$robocopy = Get-Command robocopy.exe -ErrorAction SilentlyContinue
if (-not $robocopy) { throw 'robocopy.exe not found (Windows is required).' }

$copied = 0
$mirroredDirs = 0
$currentNames = @()
foreach ($item in Get-ChildItem -LiteralPath $repoDir -Force) {
    if ($protectedDirNames -contains $item.Name) { continue }

    $currentNames += $item.Name
    $destination = Join-Path $dataDir $item.Name

    if ($item.PSIsContainer) {
        $rcArgs = @(
            $item.FullName, $destination,
            '/MIR',
            '/XD'
        ) + $protectedDirNames + @(
            '/XF'
        ) + $protectedFilePatterns + @(
            '/NFL', '/NDL', '/NJH', '/NJS', '/NP', '/R:2', '/W:1'
        )
        & robocopy.exe @rcArgs | Out-Null
        $rc = $LASTEXITCODE
        # robocopy exit codes 0-7 = success (bit mask), >= 8 = error
        if ($rc -ge 8) {
            throw "robocopy failed for '$($item.Name)' (exit code $rc)"
        }
        $mirroredDirs++
        Write-Step "  dir  $($item.Name) -> data\$($item.Name)"
    }
    else {
        Copy-Item -LiteralPath $item.FullName -Destination $destination -Force
        $copied++
    }
}

# Remove top-level items that were synced previously but no longer exist in the repo
# (never touches items that were not copied from the repo, e.g. uploads, .env, etc.).
foreach ($name in $previousTopLevel) {
    if ($currentNames -contains $name) { continue }
    if ($protectedDirNames -contains $name) { continue }
    $stale = Join-Path $dataDir $name
    if (Test-Path -LiteralPath $stale) {
        Remove-Item -LiteralPath $stale -Recurse -Force
        Write-Step "  removed stale data\$name (no longer in repo)"
    }
}

$currentNames | ConvertTo-Json | Set-Content -LiteralPath $manifestPath -Encoding UTF8

$fileCount = (Get-ChildItem -LiteralPath $dataDir -Recurse -File -Force | Measure-Object).Count
Write-Step "Sync done: $mirroredDirs folders mirrored, $copied top-level files copied, $fileCount files in data."

if ($SkipDocker) {
    Write-Step 'SkipDocker set - not running docker compose.'
    exit 0
}

$docker = Get-Command docker -ErrorAction SilentlyContinue
if (-not $docker) { throw 'docker command not found in PATH.' }

Push-Location -LiteralPath $scriptDir
try {
    & docker network inspect ezdoc-net *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning 'Network "ezdoc-net" not found. Start the API compose first (dev\audience-management-api\docker-compose.yaml) or run: docker network create ezdoc-net'
    }

    Write-Step 'Running: docker compose up -d --build'
    & docker compose up -d --build
    if ($LASTEXITCODE -ne 0) {
        throw "docker compose up -d --build failed (exit code $LASTEXITCODE)"
    }

    Write-Step 'Done. Web (gateway): http://localhost:28080'
}
finally {
    Pop-Location
}
