# Arquitectura inicial

## Componentes activos

- `apps/api`: API REST en Laravel.
- `apps/web`: cliente React + TypeScript y base visual responsiva.
- `docker/php`: runtime PHP del backend.
- `docker/nginx`: servidor local del backend.
- `database/legacy`: respaldo SQL del sistema PHP actual, solo como referencia y fuente de migración.

## Componentes que se agregarán después del primer flujo funcional

- Capacitor para Android/iOS.
- Tauri para Windows/macOS/Linux.
- SQLite e IndexedDB para trabajo sin conexión.
- Motor de sincronización e idempotencia.

No se debe importar la base heredada directamente sobre las migraciones nuevas. Se construirá un importador controlado.
