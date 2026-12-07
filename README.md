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
Las versiones directas de npm están fijadas; los Dockerfiles usan npm ci si existe package-lock.json y npm install de lo contrario. No se pudo generar un lockfile en este entorno sin acceso al registro npm. Para reproducibilidad completa ejecute `npm install --package-lock-only` en backend y frontend y suba ambos lockfiles. Se comprobaron cinco pruebas unitarias con Node y la sintaxis del servidor. El 7 de diciembre de 2026 se confirmó la construcción y publicación mediante GitHub Actions y el funcionamiento local de la consulta y edición de estudiantes. Las etiquetas concretas de GHCR y los restantes experimentos requieren verificación. El despliegue HTTPS es opcional y requiere VPS y dominio propios.

## Desarrollo con recarga en caliente

Después de ejecutar el script de inicio una vez (para crear el secreto local):

```bash
docker compose down
docker compose -f compose.yaml -f compose.dev.yaml up -d --build --wait
```

Abra http://localhost:5173. Los cambios en `frontend/src` se sincronizan con Vite y los cambios en `backend/src` reinician Node mediante `--watch`. Para volver al modo local de producción:

```bash
docker compose -f compose.yaml -f compose.dev.yaml down
docker compose up -d --build --wait
```

## Producción local desde GHCR

Mantenga `.env` y `secrets/db_password.txt` existentes. Si el paquete es privado, autentíquese con `docker login ghcr.io` usando un token autorizado (no la contraseña de GitHub). En Git Bash:

```bash
export IMAGEN_PREFIJO=ghcr.io/jdhernandez-afk/colegio
export TAG=1.0.0
docker compose pull api web
docker compose up -d --no-build --wait
docker compose ps
curl -f http://localhost:8080/api/salud
```

Las etiquetas esperadas de cada imagen son `1.0.0`, `1.0`, `sha-*` y `latest`. Revise [Actions](https://github.com/jdhernandez-afk/colegio-docker/actions) y [Packages](https://github.com/jdhernandez-afk?tab=packages). Para actualizar o revertir, seleccione con `TAG` una versión publicada y repita pull y up. No utilice down -v. Para volver a las imágenes locales, ejecute `unset IMAGEN_PREFIJO TAG`.

## Producción con HTTPS (opcional)

En un VPS con Docker, dominio apuntando al servidor y puertos 80/443 abiertos, configure en `.env` `IMAGEN_PREFIJO=ghcr.io/jdhernandez-afk/colegio`, `TAG=1.0.0`, `DOMINIO` y `ACME_EMAIL`. Genere un secreto propio antes de arrancar. Ejecute:

```bash
docker compose -f compose.yaml -f compose.prod.yaml pull
docker compose -f compose.yaml -f compose.prod.yaml up -d --no-build --wait
```

El proxy Traefik gestiona HTTPS. Este paso no se ha ejecutado; la aplicación es una demostración sin autenticación. No introducir datos reales ni publicar la demo sin controles de acceso adecuados.

## Evidencias

Ejecute `bash evidencias.sh` desde la raíz después de iniciar la aplicación en puerto 8080. El script recopila el estado de los servicios, redes, imágenes, pruebas, registros, recursos y una prueba de persistencia y restauración en una base temporal. Puede interrumpir brevemente el servicio; utiliza datos ficticios y no elimina el volumen principal. Los archivos se guardan en una carpeta `evidencias-locales-*`; revise los archivos antes de compartirlos. Para demostrar un PR fallido, cree una rama de prueba, cambie una aserción, abra un PR contra main y cierre sin fusionar después de comprobar el fallo.
