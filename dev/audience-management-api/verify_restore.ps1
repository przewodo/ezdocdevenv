<#
.SYNOPSIS
    Verifies that a database restore into the dev PostgreSQL container is complete.

.DESCRIPTION
    Copies verify_restore.sql into the container and runs it with psql.
    The SQL compares the restored database with the values extracted from
    dump-audience-management-db-202612161411-STAGING.dump:
      43 tables, 446498 rows, 37 sequences, 112 indexes, 51 foreign keys,
      43 primary keys, 20 unique constraints, 2 triggers, 2 extensions.

    Exit code 0 when every check reports PASS; 1 otherwise.

.EXAMPLE
    .\verify_restore.ps1
#>
[CmdletBinding()]
param(
    [string]$ContainerName = 'audience-postgres',
    [string]$DbName        = 'audience',
    [string]$DbUser        = 'root'
)

$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$sqlFile   = Join-Path $scriptDir 'verify_restore.sql'
if (-not (Test-Path -LiteralPath $sqlFile)) {
    throw "SQL file not found: $sqlFile"
}

$nameFilter = 'name=^/' + $ContainerName + '$'
$runningId = & docker ps --filter $nameFilter --filter 'status=running' --format '{{.ID}}'
if (-not $runningId) {
    throw "Container '$ContainerName' is not running. Start the dev stack first: docker compose up -d"
}

$containerSql = '/tmp/ezdoc-verify.sql'
& docker cp $sqlFile "${ContainerName}:$containerSql"
if ($LASTEXITCODE -ne 0) { throw "docker cp failed (exit code $LASTEXITCODE)" }

# Native stderr is captured with 2>&1; keep it from turning into a terminating error.
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$raw = & docker exec $ContainerName psql -U $DbUser -d $DbName -v ON_ERROR_STOP=1 -f $containerSql 2>&1
$rc = $LASTEXITCODE
$ErrorActionPreference = $prevEap

$lines = @($raw | ForEach-Object { $_.ToString() })
$lines | ForEach-Object { Write-Host $_ }

& docker exec $ContainerName rm -f $containerSql *> $null

if ($rc -ne 0) {
    throw "psql failed (exit code $rc) - check the psql output above."
}

$verdict = @($lines | Select-String -Pattern 'RESTORE (VERIFIED|INCOMPLETE)')
if ($verdict.Count -eq 0) {
    throw 'Verification did not produce a verdict line - check the psql output above.'
}
if ($lines -match 'RESTORE INCOMPLETE') {
    Write-Warning 'Restore verification FAILED - see the FAILURES section above.'
    exit 1
}

Write-Host '[verify-db] RESTORE VERIFIED - all checks passed.' -ForegroundColor Green
