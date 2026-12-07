# Taller de contenerización — solución y protocolo de evidencias
Los resultados indicados son esperados, salvo las pruebas unitarias registradas en PRUEBAS.txt. Ejecutar los comandos y capturar resultados reales antes de entregar si se solicitan evidencias. Comandos Bash, excepto donde se indica.

## 1. Fundamentos
- `docker run -it --rm ubuntu:24.04 bash`; dentro: `apt update && apt install -y curl`; salir y recrear. Curl no persiste porque se elimina el contenedor.
- `docker run -d --name nginx1 -p 8081:80 nginx:1.29-alpine` y `docker run -d --name nginx2 -p 8082:80 nginx:1.29-alpine`. Comprobar ambos puertos; después `docker rm -f nginx1 nginx2`.
- `docker run --rm alpine hostname` varias veces; comparar con `hostname`. UTS aísla el nombre.
- Repaso: un contenedor arranca rápido porque comparte kernel; stop detiene, rm elimina; cgroups limita recursos.

## 2. Dockerfiles
- Construir imagen simple: `docker build -f backend/Dockerfile.simple -t colegio-api:simple backend`; medir con `docker images`.
- Cambiar un comentario en src/server.js, reconstruir y observar CACHED en dependencias. Mover COPY src antes de RUN y medir nuevamente. Restaurar el orden original.
- Si existe node_modules, retirarlo temporalmente de .dockerignore y comparar contexto; restaurar exclusión.
- Repaso: RUN se ejecuta al construir; CMD al iniciar; EXPOSE no publica puertos; copiar package.json antes permite reutilizar caché.

## 3. Multi-stage
- `docker build -t colegio-api:1.0 backend` y `docker build -t colegio-web:1.0 frontend`. `docker images` para comparar con imagen simple. Valores reales pendientes.
- `docker build --target pruebas backend`. Cambiar una aserción y repetir: debe fallar. Restaurarla.
- `docker run --rm colegio-web:1.0 sh -c 'whoami; command -v node || true'`: usuario nginx, Node ausente.
- Repaso: última etapa es imagen final; construir producción no ejecuta pruebas independientes.

## 4. Persistencia y redes
Usar contenedores de prueba, no la base del proyecto. Esperar a que pg_isready responda antes de cada consulta.
```bash
docker run -d --name db-efimera -e POSTGRES_PASSWORD=clave postgres:17-alpine
docker exec db-efimera psql -U postgres -c "CREATE TABLE prueba(id int); INSERT INTO prueba VALUES(1);"
docker rm -fv db-efimera
docker run -d --name db-efimera -e POSTGRES_PASSWORD=clave postgres:17-alpine
docker exec db-efimera psql -U postgres -c "SELECT * FROM prueba;"
docker rm -fv db-efimera
docker network create red-colegio
docker volume create datos-prueba
docker run -d --name db-prueba --network red-colegio --network-alias db -e POSTGRES_PASSWORD=clave -v datos-prueba:/var/lib/postgresql/data postgres:17-alpine
docker exec db-prueba psql -U postgres -c "CREATE TABLE prueba(id int); INSERT INTO prueba VALUES(1);"
docker rm -f db-prueba
docker run -d --name db-prueba --network red-colegio --network-alias db -e POSTGRES_PASSWORD=clave -v datos-prueba:/var/lib/postgresql/data postgres:17-alpine
docker exec db-prueba psql -U postgres -c "SELECT * FROM prueba;"
docker run --rm --network red-colegio alpine nslookup db
docker exec db-prueba pg_dump -U postgres postgres > respaldo.sql
docker rm -f db-prueba
docker volume rm datos-prueba
docker run -d --name db-prueba -e POSTGRES_PASSWORD=clave -v datos-prueba:/var/lib/postgresql/data postgres:17-alpine
docker exec -i db-prueba psql -U postgres -v ON_ERROR_STOP=1 postgres < respaldo.sql
docker exec db-prueba psql -U postgres -c "SELECT * FROM prueba;"
docker rm -f db-prueba
docker volume rm datos-prueba
docker network rm red-colegio
```
Resultado: sin reutilizar almacenamiento no se encuentra tabla; con volumen persiste; DNS resuelve db; respaldo recupera fila 1. Repaso: volumen administrado es independiente de rutas locales; la API llega a db:5432 sin publicar el puerto.

## 5. Compose
- Ejecutar script iniciar y `docker compose ps`. DB y API deben estar healthy.
- `docker compose stop db`; `curl -i http://localhost:8080/api/salud`; esperar healthcheck, `docker compose ps`; `docker compose start db`. Se espera HTTP 503 y API unhealthy, seguido de recuperación.
- `docker compose -f compose.yaml -f compose.dev.yaml config`: web publica 5173 en lugar de 8080.
- Repaso: down conserva volumen; down -v lo elimina. Secretos evitan exponer contraseña en variables de entorno.

## 6. Registro y CI/CD
```bash
docker tag colegio-api:local ghcr.io/jdhernandez-afk/colegio-api:0.1.0
docker push ghcr.io/jdhernandez-afk/colegio-api:0.1.0
docker pull ghcr.io/jdhernandez-afk/colegio-api:0.1.0
```
Autenticar previamente con token autorizado. Seguir README para subir el repositorio y etiqueta v1.0.0. Revisar Actions y Packages. Crear rama de prueba, alterar una aserción, subirla y abrir PR hacia main: CI debe fallar y no publicar. Cerrar PR sin fusionar.

## 7. Producción y observabilidad
- `docker stats` y en otra terminal `for i in $(seq 1 100); do curl -s http://localhost:8080/api/estudiantes >/dev/null; done`.
- Provocar 404: `curl -i http://localhost:8080/api/inexistente`; filtrar `docker compose logs api | grep -E '"estado":4[0-9]{2}'`.
- Opcional VPS: definir IMAGEN_PREFIJO=ghcr.io/jdhernandez-afk/colegio, TAG=1.0.0, DOMINIO y ACME_EMAIL en .env. Configurar DNS y puertos 80/443; descargar con `docker compose -f compose.yaml -f compose.prod.yaml pull` y arrancar con `docker compose -f compose.yaml -f compose.prod.yaml up -d --no-build`. Verificar HTTPS. No exponer información real: la demo no tiene autenticación.

## Conclusión
Docker estandariza los entornos; multi-stage reduce componentes innecesarios; los volúmenes preservan datos y las redes aíslan servicios. Compose organiza la ejecución y GitHub Actions automatiza pruebas y publicación. La validación de integración, registro y despliegue requiere ejecutar la infraestructura real.
