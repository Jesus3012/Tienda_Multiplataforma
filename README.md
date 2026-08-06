# Tienda Universal V2 — inicio del proyecto

Este paquete crea el núcleo del nuevo sistema:

- Laravel 13 como API.
- React + TypeScript + Vite como frontend.
- Tailwind CSS.
- React Router.
- TanStack Query.
- Axios, Zod, React Hook Form y Zustand.
- MariaDB en Docker.
- Mailpit para revisar correos de desarrollo.
- Nginx y PHP 8.3 en Docker.

## 1. Requisitos de Windows

Instala y abre:

1. Git for Windows.
2. Node.js 24 LTS.
3. Docker Desktop usando WSL 2.
4. Visual Studio Code.

No necesitas instalar PHP, Composer, Apache ni MariaDB localmente para esta base.

## 2. Crear el proyecto

Abre PowerShell dentro de esta carpeta y ejecuta:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\00-verificar-requisitos.ps1
.\scripts\01-crear-proyecto.ps1
```

El instalador descargará Laravel y React, instalará dependencias, levantará Docker, creará la base y ejecutará las pruebas iniciales.

## 3. Iniciar cada día

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\02-iniciar-desarrollo.ps1
```

Direcciones locales:

- Frontend: `http://localhost:5173`
- Estado de API: `http://localhost:8080/api/health`
- Mailpit: `http://localhost:8025`
- MariaDB desde Windows: `127.0.0.1:3307`

## 4. Detener

```powershell
.\scripts\03-detener-proyecto.ps1
```

No uses `-EliminarDatos` salvo que quieras borrar completamente la base local.

## 5. Primer commit

```powershell
git status
git commit -m "chore: iniciar Tienda Universal V2"
```

## 6. Siguiente trabajo

Una vez que esta pantalla inicial abra correctamente, el siguiente bloque es construir las migraciones base:

1. Empresas.
2. Sucursales.
3. Usuarios y roles.
4. Almacenes.
5. Productos y códigos de barras.
6. Existencias y movimientos.

Capacitor y Tauri se instalarán después de cerrar el primer flujo web/API. Así evitamos agregar Android Studio, Rust y herramientas pesadas antes de tener una base funcional.
