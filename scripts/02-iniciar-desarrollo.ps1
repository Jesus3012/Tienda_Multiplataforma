[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = (Resolve-Path (Join-Path $ScriptDir '..')).Path
$WebPath = Join-Path $ProjectRoot 'apps/web'

Set-Location $ProjectRoot

docker compose up -d

Write-Host "`nServicios iniciados:" -ForegroundColor Green
Write-Host '  API:     http://localhost:8080/api/health'
Write-Host '  Mailpit: http://localhost:8025'
Write-Host '  Web:     http://localhost:5173'
Write-Host "`nPresiona Ctrl+C para detener Vite; Docker seguirá activo." -ForegroundColor Yellow

Set-Location $WebPath
npm run dev
