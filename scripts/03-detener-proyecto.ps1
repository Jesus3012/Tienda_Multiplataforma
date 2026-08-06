[CmdletBinding()]
param(
    [switch]$EliminarDatos
)

$ErrorActionPreference = 'Stop'
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = (Resolve-Path (Join-Path $ScriptDir '..')).Path
Set-Location $ProjectRoot

if ($EliminarDatos) {
    Write-Warning 'Se eliminarán contenedores y el volumen de MariaDB.'
    docker compose down -v
}
else {
    docker compose down
}
