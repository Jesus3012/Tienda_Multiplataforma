[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function Test-Command {
    param(
        [Parameter(Mandatory)]
        [string]$Name,
        [Parameter(Mandatory)]
        [string]$InstallHint
    )

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Host "[FALTA] $Name" -ForegroundColor Red
        Write-Host "        $InstallHint" -ForegroundColor Yellow
        return $false
    }

    Write-Host "[OK] $Name" -ForegroundColor Green
    return $true
}

Write-Host "`nVerificando requisitos de Tienda Universal V2...`n" -ForegroundColor Cyan

$allGood = $true
$allGood = (Test-Command -Name 'git' -InstallHint 'Instala Git for Windows.') -and $allGood
$allGood = (Test-Command -Name 'node' -InstallHint 'Instala Node.js 24 LTS.') -and $allGood
$allGood = (Test-Command -Name 'npm' -InstallHint 'NPM se instala junto con Node.js.') -and $allGood
$allGood = (Test-Command -Name 'docker' -InstallHint 'Instala Docker Desktop y habilita WSL 2.') -and $allGood

if (Get-Command node -ErrorAction SilentlyContinue) {
    $nodeVersion = (& node --version).TrimStart('v')
    $major = [int]($nodeVersion.Split('.')[0])
    Write-Host "Node detectado: v$nodeVersion"
    if ($major -lt 22) {
        Write-Host '[FALTA] Se requiere Node 22.12+; recomendamos Node 24 LTS.' -ForegroundColor Red
        $allGood = $false
    }
}

if (Get-Command docker -ErrorAction SilentlyContinue) {
    try {
        docker info *> $null
        Write-Host '[OK] Docker Desktop está iniciado.' -ForegroundColor Green
    }
    catch {
        Write-Host '[FALTA] Docker está instalado, pero Docker Desktop no está iniciado.' -ForegroundColor Red
        $allGood = $false
    }
}

if (-not $allGood) {
    Write-Host "`nCorrige los requisitos marcados y vuelve a ejecutar este archivo." -ForegroundColor Yellow
    exit 1
}

Write-Host "`nTodos los requisitos básicos están listos." -ForegroundColor Green
