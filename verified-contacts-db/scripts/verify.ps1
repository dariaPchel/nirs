# Checks that the container is healthy, each of the six tables has 10 rows,
# and the phone -> INN/address lookup returns the expected organization.

$ErrorActionPreference = 'Continue'
$projectDir = Split-Path -Parent $PSScriptRoot
Set-Location $projectDir

$container = 'verified-contacts-postgres'
$dbUser = 'vc_user'
$dbName = 'verified_contacts'

Write-Host 'Starting PostgreSQL with docker compose...'
docker compose up -d
if ($LASTEXITCODE -ne 0) { throw 'docker compose up failed.' }

$status = ''
for ($i = 0; $i -lt 30; $i++) {
    $status = (docker inspect --format '{{.State.Health.Status}}' $container 2>$null)
    if ($status -eq 'healthy') { break }
    Start-Sleep -Seconds 2
}

if ($status -ne 'healthy') {
    throw "Container $container is not healthy (last state: '$status')."
}

Write-Host 'Container is healthy.'

$counts = docker exec -i $container psql -U $dbUser -d $dbName -At -F '|' -c 'SELECT table_name, row_count FROM v_row_counts;'
if ($LASTEXITCODE -ne 0) { throw 'Could not read v_row_counts.' }

$badRows = @()
$tablesSeen = 0
foreach ($line in $counts) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $parts = $line -split '\|'
    if ($parts.Count -ne 2) { continue }
    $tablesSeen++
    $tableName = $parts[0]
    $rowCount = [int]$parts[1]
    Write-Host ("  {0}: {1}" -f $tableName, $rowCount)
    if ($rowCount -ne 10) { $badRows += "$tableName=$rowCount" }
}

if ($tablesSeen -ne 6) { throw "Expected 6 tables, got $tablesSeen." }
if ($badRows.Count -gt 0) { throw ('Not 10 rows in: ' + ($badRows -join ', ')) }

$sample = docker exec -i $container psql -U $dbUser -d $dbName -At -F '|' -c "SELECT display_name, inn, address_text FROM v_phone_lookup WHERE phone_e164 = '+78005555550';"
if ($LASTEXITCODE -ne 0) { throw 'Phone lookup query failed.' }

if ($sample -notmatch '7707083893') {
    throw 'The control lookup for the Sberbank number did not return the expected INN.'
}

Write-Host "Phone lookup OK: $sample"
Write-Host 'OK: 6 tables, 10 rows each; phone -> INN/address lookup works.'
