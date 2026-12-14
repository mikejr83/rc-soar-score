# scripts/restore-pg-container.ps1
# Dumps a PostgreSQL database described by a connection string and restores it
# as a clean copy into a database on the local PostgreSQL Docker container.
# Both pg_dump and psql run inside the container, so the host needs only Docker
# and the source database must be reachable from the container (a source on this
# Windows host is reached as host.docker.internal, not localhost).
#
# The target database is dropped and recreated before the restore, so the
# result is a faithful copy of the source.
#
#   ./scripts/restore-pg-container.ps1 `
#       -SourceUri 'postgresql://user:pass@db.example.com:5432' `
#       -SourceDatabase mydb `
#       -Container my-postgres -Database copy_of_mydb
#
# Exit code is 0 on success, non-zero on failure.

param(
    # Connection string for the source server, e.g.
    # postgresql://user:password@host:5432/dbname. The database to dump is taken
    # from -SourceDatabase when given, otherwise from the database named in the
    # URL (the URL must name a database in that case).
    [Parameter(Mandatory = $true)]
    [string]$SourceUri,
    # Source database to dump from the server named by SourceUri. When omitted,
    # the database named in SourceUri is used.
    [string]$SourceDatabase = '',
    # Name of the running PostgreSQL Docker container to restore into.
    [Parameter(Mandatory = $true)]
    [string]$Container,
    # Name of the target database to create and fill in the container.
    # Defaults to the server's standard database name.
    [string]$Database = 'rc_soar_score'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host 'docker was not found on PATH.' -ForegroundColor Red
    exit 1
}
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host 'The Docker daemon is not running.' -ForegroundColor Red
    exit 1
}
# The container must exist and be running; pg_dump and psql run inside it.
docker inspect -f '{{.State.Running}}' $Container *> $null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Container '$Container' was not found." -ForegroundColor Red
    exit 1
}
$running = docker inspect -f '{{.State.Running}}' $Container
if ($running -ne 'true') {
    Write-Host "Container '$Container' exists but is not running." -ForegroundColor Red
    exit 1
}

# The source connection string supplies the server. -SourceDatabase, when
# given, overrides any database named in the URL; otherwise the database must
# be named in the URL. Rebuild the connection string from the source server's
# scheme and authority plus the chosen database, dropping any query string.
$sep = $SourceUri.IndexOf('://')
if ($sep -lt 0) {
    Write-Host 'SourceUri is not a connection string (expected postgresql://...).' -ForegroundColor Red
    exit 1
}
$rest = $SourceUri.Substring($sep + 3)
$slash = $rest.IndexOf('/')
$authority = $rest
$uriPath = ''
if ($slash -ge 0) {
    $authority = $rest.Substring(0, $slash)
    $uriPath = $rest.Substring($slash + 1)
    $q = $uriPath.IndexOf('?')
    if ($q -ge 0) { $uriPath = $uriPath.Substring(0, $q) }
}
$uriDb = $uriPath
if ($SourceDatabase -ne '') {
    # An explicit database wins over any database already in the URL.
    $uriDb = $SourceDatabase
}
if ($uriDb -eq '') {
    Write-Host 'No source database: pass -SourceDatabase or name it in SourceUri, e.g. postgresql://user:password@host/db' -ForegroundColor Red
    exit 1
}
$sourceDbName = $uriDb
$uriDb = $SourceUri.Substring(0, $sep + 3) + $authority + '/' + $uriDb

# Quoted forms of the database name: a single-quoted string literal for the
# datname comparison, and a double-quoted identifier for DROP/CREATE DATABASE.
$sqlDbLiteral = "'" + ($Database.Replace("'", "''")) + "'"
$sqlDbId = '"' + ($Database.Replace('"', '""')) + '"'

Write-Host "==> Preparing target database $Database in container $Container" -ForegroundColor Cyan
# Terminate any open sessions, drop the target database, and recreate it empty.
# Each statement is a separate -c (its own transaction); DROP DATABASE cannot run
# inside a transaction block, so it must not be grouped with the others.
$terminate = "SELECT pg_terminate_backend(pid) FROM pg_stat_activity " +
    "WHERE datname = $sqlDbLiteral AND pid <> pg_backend_pid();"
$drop = "DROP DATABASE IF EXISTS $sqlDbId;"
$create = "CREATE DATABASE $sqlDbId;"
$prepareArgs = @('-i', $Container, 'psql', '-U', 'postgres', '-d', 'postgres',
    '-v', 'ON_ERROR_STOP=1', '-c', $terminate, '-c', $drop, '-c', $create)
docker exec @prepareArgs
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Could not prepare the target database.' -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "==> Restoring from $sourceDbName on $authority" -ForegroundColor Cyan
# pg_dump gets the source as a full connection URI via its -d argument (pg_dump
# ignores the PGCONNECT_URI env var, which only psql honours). The dump goes to a
# temp file inside the container and is fed to psql; set -e aborts on either
# failure so a bad dump cannot pass, and the temp file is removed afterwards.
# The --no-* flags drop ownership, privilege and comment statements that
# reference the source server's roles (e.g. a Neon owner), which do not exist
# here; the restoring postgres user owns every restored object instead. Lines
# setting Neon-only column parameters (pg_attver) are filtered out, since stock
# PostgreSQL does not recognise them. The script is piped to bash on stdin
# (rather than via `bash -c`) so the connection string reaches the container
# without shell-quoting issues.
$restoreScript = @'
set -e
tmp=$(mktemp)
pg_dump -d "$PG_CONN" --format=plain --no-owner --no-privileges --no-comments | grep -v pg_attver > "$tmp"
psql -U postgres -d "$TARGET_DB" -v ON_ERROR_STOP=1 -f "$tmp"
rm -f "$tmp"
'@
$restoreScript | docker exec -i -e "PG_CONN=$uriDb" -e "TARGET_DB=$Database" $Container bash
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Restore failed.' -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "Done. $sourceDbName restored to $Database in $Container." -ForegroundColor Green
exit 0
