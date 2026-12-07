# Colegio Docker
Taller de Programación Web: React, Express y PostgreSQL. Implementación nueva basada en la guía del curso; no se suministró el código original. Datos de ejemplo ficticios. Es una aplicación académica sin autenticación; no introducir datos personales reales ni exponerla públicamente sin controles de acceso.

## Arranque (Windows)
Abra Docker Desktop. En PowerShell, dentro de esta carpeta:

```powershell
powershell -ExecutionPolicy Bypass -File .\iniciar.ps1
```

En Bash: `bash iniciar.sh`. Abra http://localhost:8080. API: http://localhost:8080/api/salud. El script crea el secreto local sin subirlo a Git.

## Comandos
- `docker compose ps`: estado de servicios.
- `docker compose logs api`: registros de peticiones.
- `docker compose --profile herramientas up -d`: Adminer en localhost:8081; servidor db, usuario y base colegio, contraseña en secrets/db_password.txt.
- `docker compose -f compose.yaml -f compose.dev.yaml up --build`: desarrollo en puerto 5173.
- `docker build --target pruebas ./backend`: pruebas unitarias.
- `docker compose down`: detener conservando datos.
- `docker compose down -v`: **borra datos**, usar exclusivamente para pruebas desechables.

## Publicación en GitHub
Cree un repositorio vacío llamado colegio-docker en https://github.com/new. Desde esta carpeta ejecute:

```bash
git init -b main
git add .
git commit -m "Implementar taller de contenerizacion"
git remote add origin https://github.com/jdhernandez-afk/colegio-docker.git
git push -u origin main
git tag v1.0.0
git push origin v1.0.0
```
Autentíquese con Git Credential Manager o GitHub CLI, nunca incluya una contraseña en el repositorio. Actions ejecuta las pruebas e integración y, si pasan, publica API y web en GHCR. Revise Actions y Packages. Si el repositorio es privado, conceda acceso al docente. Para publicar manualmente la versión 0.1.0, use un token classic con write:packages mediante docker login ghcr.io --password-stdin, y consulte TALLER.md.

## Dependencias y alcance
Las versiones directas de npm están fijadas; los Dockerfiles usan npm ci si existe package-lock.json y npm install de lo contrario. No se pudo generar un lockfile en este entorno sin acceso al registro npm. Para reproducibilidad completa ejecute `npm install --package-lock-only` en backend y frontend y suba ambos lockfiles. Se comprobaron cinco pruebas unitarias con Node y la sintaxis del servidor. Docker no está disponible en el entorno de generación: construcción, integración y publicación pendientes de verificación. El despliegue HTTPS es opcional y requiere VPS y dominio propios.
