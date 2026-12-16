<#
.SYNOPSIS
    Restore a PostgreSQL dump into the dev database running in Docker (container audience-postgres, database audience).

.DESCRIPTION
    Copies the given dump file into the container and runs pg_restore with
    --clean --if-exists --no-owner --no-privileges against database "audience".

.PARAMETER DumpFile
    Path to the dump file (pg_dump custom format, usually *.dump).
    Relative paths are resolved from the current directory first, then from the script directory.
    If the .dump extension is omitted, it is appended automatically.

.EXAMPLE
    .\restore_database.ps1 .\ezdoc.dump

.EXAMPLE
    .\restore_database.ps1 ezdoc
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$DumpFile
)

$ErrorActionPreference = 'Stop'

$scriptDir     = $PSScriptRoot
$containerName = 'audience-postgres'
$dbName        = 'audience'
$dbUser        = 'root'

function Write-Step([string]$message) {
    Write-Host "[restore-db] $message" -ForegroundColor Cyan
}

# --- Resolve the dump file path -------------------------------------------------
$candidate = $DumpFile
if (-not (Test-Path -LiteralPath $candidate)) {
    $inScriptDir = Join-Path $scriptDir $DumpFile
    if (Test-Path -LiteralPath $inScriptDir) {
        $candidate = $inScriptDir
    }
    elseif (-not $DumpFile.EndsWith('.dump', [System.StringComparison]::OrdinalIgnoreCase)) {
        $withExt = Join-Path $scriptDir ($DumpFile + '.dump')
        if (Test-Path -LiteralPath $withExt) {
            $candidate = $withExt
        }
    }
}
if (-not (Test-Path -LiteralPath $candidate)) {
    throw "Dump file not found: $DumpFile"
}
$dumpPath = (Resolve-Path -LiteralPath $candidate).Path

# --- Docker / container checks ---------------------------------------------------
$docker = Get-Command docker -ErrorAction SilentlyContinue
if (-not $docker) { throw 'docker command not found in PATH.' }

$nameFilter = 'name=^/' + $containerName + '$'
$runningId = (& docker ps --filter $nameFilter --filter 'status=running' --format '{{.ID}}')
if (-not $runningId) {
    $anyId = (& docker ps -a --filter $nameFilter --format '{{.ID}}')
    if (-not $anyId) {
        throw "Container '$containerName' not found. Start the dev stack first: cd dev\audience-management-api; docker compose up -d"
    }
    throw "Container '$containerName' exists but is not running. Start it with: cd dev\audience-management-api; docker compose up -d"
}

# --- Copy dump into the container ------------------------------------------------
$containerPath = '/tmp/ezdoc-restore.dump'
Write-Step "Copying '$dumpPath' -> ${containerName}:$containerPath"
& docker cp $dumpPath "${containerName}:$containerPath"
if ($LASTEXITCODE -ne 0) { throw "docker cp failed (exit code $LASTEXITCODE)" }

# --- Restore ---------------------------------------------------------------------
Write-Step "Restoring into database '$dbName' as user '$dbUser'..."
& docker exec $containerName pg_restore -U $dbUser -d $dbName --clean --if-exists --no-owner --no-privileges $containerPath
$rc = $LASTEXITCODE

# Remove the temporary file from inside the container
& docker exec $containerName rm -f $containerPath *> $null

if ($rc -ge 2) {
    throw "pg_restore failed (exit code $rc) - check the messages above."
}
if ($rc -eq 1) {
    Write-Warning 'pg_restore finished with warnings (exit code 1) - check the messages above.'
}

# --- Verify ----------------------------------------------------------------------
Write-Step "Restore finished. Current tables in '$dbName':"
& docker exec $containerName psql -U $dbUser -d $dbName -c '\dt'
if ($LASTEXITCODE -ne 0) {
    Write-Warning 'Could not list tables (psql failed) - check the container state.'
}
