# AgendaTurnos

Portal web estático de información y solicitud de horas médicas (datos simulados), servido con Nginx en Docker.
Proyecto académico IACC - DevOps, Unidad 3.

## Estructura
```
src/ (index.html, styles.css, verificacion.html)
Dockerfile · docker-compose.yml · .gitignore · .dockerignore
.github/workflows/ci-cd.yml   # pipeline build -> test -> deploy (simulado)
scripts/                      # scripts para generar evidencia local
evidencias/                   # salidas de comandos y capturas
```

## Requisitos
Git, Docker Desktop (iniciado) y un navegador. No se usan credenciales ni datos reales.

## Ejecución local
```bash
git clone https://github.com/rist1694/agendaturnos-cicd.git
cd agendaturnos-cicd
docker compose up -d --build
docker compose ps
```
- Portal: http://localhost:8080
- Verificación: http://localhost:8080/verificacion.html
- Logs: `docker logs agendaturnos-web`
- Métricas: `docker stats --no-stream agendaturnos-web`
- Detener: `docker compose down`

## Pipeline (GitHub Actions)
| Job | Cuándo | Qué hace |
|---|---|---|
| build | push y pull request | valida archivos, construye la imagen |
| test | tras build | levanta contenedor y prueba `/`, `/verificacion.html` (200) y ruta inexistente (404) |
| deploy | tras test, solo push a `main` | `docker compose up -d`, `ps`, consulta verificación, logs y `down` |

## Evidencia de monitoreo
`scripts/evidencias.ps1` (Windows) o `scripts/evidencias.sh` generan las salidas de `docker stats` y `docker logs` en `evidencias/`.
