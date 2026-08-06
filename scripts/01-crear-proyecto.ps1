[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = (Resolve-Path (Join-Path $ScriptDir '..')).Path
$AppsPath = Join-Path $ProjectRoot 'apps'
$ApiPath = Join-Path $AppsPath 'api'
$WebPath = Join-Path $AppsPath 'web'

function Write-Step {
    param([string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Set-EnvValue {
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$Key,
        [Parameter(Mandatory)] [string]$Value
    )

    $content = Get-Content $Path -Raw
    $escapedKey = [Regex]::Escape($Key)

    if ($content -match "(?m)^$escapedKey=") {
        $content = [Regex]::Replace($content, "(?m)^$escapedKey=.*$", "$Key=$Value")
    }
    else {
        $content = $content.TrimEnd() + "`r`n$Key=$Value`r`n"
    }

    Set-Content -Path $Path -Value $content -Encoding UTF8
}

Write-Step 'Verificando requisitos'
& (Join-Path $ScriptDir '00-verificar-requisitos.ps1')

Set-Location $ProjectRoot

if (-not (Test-Path (Join-Path $ProjectRoot '.env'))) {
    Copy-Item (Join-Path $ProjectRoot '.env.example') (Join-Path $ProjectRoot '.env')
}

if (-not (Test-Path (Join-Path $ProjectRoot '.git'))) {
    Write-Step 'Inicializando repositorio Git'
    git init
    git branch -M main
}

if (-not (Test-Path (Join-Path $ApiPath 'artisan'))) {
    Write-Step 'Creando API Laravel 13 mediante Composer en Docker'
    New-Item -ItemType Directory -Force -Path $AppsPath | Out-Null

    docker run --rm `
        --mount "type=bind,source=$AppsPath,target=/app" `
        --workdir /app `
        composer:2 `
        create-project laravel/laravel:^13.0 api --no-interaction
}
else {
    Write-Host 'Laravel ya existe; se conserva la instalación.' -ForegroundColor DarkYellow
}

if (-not (Test-Path (Join-Path $WebPath 'package.json'))) {
    Write-Step 'Creando frontend React + TypeScript con Vite'
    npm create vite@latest apps/web -- --template react-ts
}
else {
    Write-Host 'React ya existe; se conserva la instalación.' -ForegroundColor DarkYellow
}

Write-Step 'Instalando dependencias del frontend'
Push-Location $WebPath
try {
    npm install
    npm install react-router @tanstack/react-query axios zod react-hook-form @hookform/resolvers zustand lucide-react date-fns
    npm install --save-dev tailwindcss @tailwindcss/vite @tanstack/eslint-plugin-query prettier
}
finally {
    Pop-Location
}

Write-Step 'Configurando Tailwind, cliente API y pantalla inicial'

$viteConfig = @'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    port: 5173,
    strictPort: true,
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true,
      },
    },
  },
})
'@
Set-Content -Path (Join-Path $WebPath 'vite.config.ts') -Value $viteConfig -Encoding UTF8

$indexCss = @'
@import "tailwindcss";

:root {
  font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  color: #172033;
  background: #f5f7fb;
  font-synthesis: none;
  text-rendering: optimizeLegibility;
}

* {
  box-sizing: border-box;
}

body {
  margin: 0;
  min-width: 320px;
  min-height: 100vh;
}

button,
input,
select,
textarea {
  font: inherit;
}
'@
Set-Content -Path (Join-Path $WebPath 'src/index.css') -Value $indexCss -Encoding UTF8

New-Item -ItemType Directory -Force -Path (Join-Path $WebPath 'src/lib') | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $WebPath 'src/pages') | Out-Null

$apiClient = @'
import axios from 'axios'

export const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL ?? '/api',
  withCredentials: true,
  headers: {
    Accept: 'application/json',
  },
})
'@
Set-Content -Path (Join-Path $WebPath 'src/lib/api.ts') -Value $apiClient -Encoding UTF8

$welcomePage = @'
import { CheckCircle2, Database, MonitorSmartphone, Server } from 'lucide-react'

const services = [
  { label: 'API Laravel', icon: Server, value: 'http://localhost:8080' },
  { label: 'React + Vite', icon: MonitorSmartphone, value: 'http://localhost:5173' },
  { label: 'MariaDB', icon: Database, value: 'localhost:3307' },
]

export function WelcomePage() {
  return (
    <main className="min-h-screen px-5 py-10 sm:px-8">
      <section className="mx-auto max-w-5xl overflow-hidden rounded-[28px] border border-slate-200 bg-white shadow-xl shadow-slate-200/60">
        <div className="border-b border-slate-100 px-6 py-8 sm:px-10">
          <span className="inline-flex items-center gap-2 rounded-full bg-emerald-50 px-3 py-1 text-sm font-semibold text-emerald-700">
            <CheckCircle2 size={16} /> Proyecto inicializado
          </span>
          <h1 className="mt-5 text-3xl font-black tracking-tight text-slate-900 sm:text-5xl">
            Tienda Universal V2
          </h1>
          <p className="mt-4 max-w-2xl text-base leading-7 text-slate-600 sm:text-lg">
            Base multiplataforma preparada para construir el POS, inventario, caja,
            sucursales y sincronización sin conexión.
          </p>
        </div>

        <div className="grid gap-4 p-6 sm:grid-cols-3 sm:p-10">
          {services.map(({ label, icon: Icon, value }) => (
            <article key={label} className="rounded-2xl border border-slate-200 bg-slate-50 p-5">
              <Icon className="text-slate-700" size={24} />
              <h2 className="mt-4 font-bold text-slate-900">{label}</h2>
              <p className="mt-1 break-all text-sm text-slate-500">{value}</p>
            </article>
          ))}
        </div>
      </section>
    </main>
  )
}
'@
Set-Content -Path (Join-Path $WebPath 'src/pages/WelcomePage.tsx') -Value $welcomePage -Encoding UTF8

$appTsx = @'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { BrowserRouter, Route, Routes } from 'react-router'
import { WelcomePage } from './pages/WelcomePage'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
})

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <Routes>
          <Route path="*" element={<WelcomePage />} />
        </Routes>
      </BrowserRouter>
    </QueryClientProvider>
  )
}
'@
Set-Content -Path (Join-Path $WebPath 'src/App.tsx') -Value $appTsx -Encoding UTF8

$webEnv = @'
VITE_API_URL=/api
'@
Set-Content -Path (Join-Path $WebPath '.env.example') -Value $webEnv -Encoding UTF8

Write-Step 'Configurando variables de Laravel para Docker'
$apiEnv = Join-Path $ApiPath '.env'
if (-not (Test-Path $apiEnv)) {
    Copy-Item (Join-Path $ApiPath '.env.example') $apiEnv
}

Set-EnvValue -Path $apiEnv -Key 'APP_NAME' -Value '"Tienda Universal V2"'
Set-EnvValue -Path $apiEnv -Key 'APP_URL' -Value 'http://localhost:8080'
Set-EnvValue -Path $apiEnv -Key 'FRONTEND_URL' -Value 'http://localhost:5173'
Set-EnvValue -Path $apiEnv -Key 'DB_CONNECTION' -Value 'mysql'
Set-EnvValue -Path $apiEnv -Key 'DB_HOST' -Value 'db'
Set-EnvValue -Path $apiEnv -Key 'DB_PORT' -Value '3306'
Set-EnvValue -Path $apiEnv -Key 'DB_DATABASE' -Value 'tienda_universal_v2'
Set-EnvValue -Path $apiEnv -Key 'DB_USERNAME' -Value 'tienda'
Set-EnvValue -Path $apiEnv -Key 'DB_PASSWORD' -Value 'tienda_local'
Set-EnvValue -Path $apiEnv -Key 'MAIL_MAILER' -Value 'smtp'
Set-EnvValue -Path $apiEnv -Key 'MAIL_HOST' -Value 'mailpit'
Set-EnvValue -Path $apiEnv -Key 'MAIL_PORT' -Value '1025'
Set-EnvValue -Path $apiEnv -Key 'MAIL_USERNAME' -Value 'null'
Set-EnvValue -Path $apiEnv -Key 'MAIL_PASSWORD' -Value 'null'
Set-EnvValue -Path $apiEnv -Key 'MAIL_ENCRYPTION' -Value 'null'
Set-EnvValue -Path $apiEnv -Key 'MAIL_FROM_ADDRESS' -Value '"no-reply@tienda-universal.local"'
Set-EnvValue -Path $apiEnv -Key 'MAIL_FROM_NAME' -Value '"${APP_NAME}"'
Set-EnvValue -Path $apiEnv -Key 'SANCTUM_STATEFUL_DOMAINS' -Value 'localhost:5173,127.0.0.1:5173'
Set-EnvValue -Path $apiEnv -Key 'SESSION_DOMAIN' -Value 'localhost'

Write-Step 'Construyendo y levantando servicios Docker'
docker compose up -d --build

Write-Step 'Instalando soporte API y Laravel Sanctum'
docker compose exec -T api composer install --no-interaction --prefer-dist
docker compose exec -T api php artisan key:generate --force
docker compose exec -T api php artisan install:api --no-interaction

$apiRoutes = @'
<?php

use Illuminate\Support\Facades\Route;

Route::get('/health', static function (): array {
    return [
        'ok' => true,
        'service' => 'tienda-universal-api',
        'timestamp' => now()->toIso8601String(),
    ];
});
'@
Set-Content -Path (Join-Path $ApiPath 'routes/api.php') -Value $apiRoutes -Encoding UTF8

docker compose exec -T api php artisan optimize:clear
docker compose exec -T api php artisan migrate --force

Write-Step 'Validando compilación del frontend'
Push-Location $WebPath
try {
    npm run build
}
finally {
    Pop-Location
}

Write-Step 'Validando pruebas iniciales del backend'
docker compose exec -T api php artisan test

Write-Step 'Creando primer estado de Git'
git add .
Write-Host 'Archivos preparados en Git. Revisa los cambios y después ejecuta:' -ForegroundColor Green
Write-Host '  git commit -m "chore: iniciar Tienda Universal V2"' -ForegroundColor White

Write-Host "`nProyecto creado correctamente." -ForegroundColor Green
Write-Host 'API:      http://localhost:8080/api/health'
Write-Host 'Frontend: ejecuta .\scripts\02-iniciar-desarrollo.ps1'
Write-Host 'Mailpit:  http://localhost:8025'
