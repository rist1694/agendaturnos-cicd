# Genera la evidencia de las Actividades 3, 4 y 5 (PowerShell, Windows)
# Uso: desde la raiz del repo ->  powershell -ExecutionPolicy Bypass -File scripts\evidencias.ps1
$ErrorActionPreference = "Continue"
$c = "agendaturnos-web"
$out = "evidencias"; New-Item -ItemType Directory -Force $out | Out-Null

function Stamp($t){ "=== $t | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ===" }

docker compose down 2>$null | Out-Null
(Stamp "docker compose up -d") | Tee-Object "$out\01_compose_up.txt"
docker compose up -d --build 2>&1 | Tee-Object -Append "$out\01_compose_up.txt"
Start-Sleep 12
(Stamp "docker compose ps") | Tee-Object "$out\02_compose_ps.txt"
docker compose ps 2>&1 | Tee-Object -Append "$out\02_compose_ps.txt"
(Stamp "verificacion.html") | Tee-Object "$out\03_verificacion.txt"
curl.exe -i http://localhost:8080/verificacion.html 2>&1 | Tee-Object -Append "$out\03_verificacion.txt"

# Medicion 1: servicio recien iniciado
(Stamp "docker stats 1 - recien iniciado") | Tee-Object "$out\04_stats_1.txt"
docker stats --no-stream $c 2>&1 | Tee-Object -Append "$out\04_stats_1.txt"

# 25 solicitudes (principal y verificacion)
1..13 | ForEach-Object { curl.exe -s -o NUL http://localhost:8080/ }
1..12 | ForEach-Object { curl.exe -s -o NUL http://localhost:8080/verificacion.html }
(Stamp "docker stats 2 - despues de 25 solicitudes") | Tee-Object "$out\05_stats_2.txt"
docker stats --no-stream $c 2>&1 | Tee-Object -Append "$out\05_stats_2.txt"

# Reposo 60 s sin solicitudes (el healthcheck de Compose sigue activo)
Start-Sleep 60
(Stamp "docker stats 3 - tras 60 s sin solicitudes") | Tee-Object "$out\06_stats_3.txt"
docker stats --no-stream $c 2>&1 | Tee-Object -Append "$out\06_stats_3.txt"

# Actividad 5: accesos controlados
curl.exe -s -o NUL -w "principal: %{http_code}`n" http://localhost:8080/ | Tee-Object "$out\07_accesos.txt"
curl.exe -s -o NUL -w "verificacion: %{http_code}`n" http://localhost:8080/verificacion.html | Tee-Object -Append "$out\07_accesos.txt"
curl.exe -s -o NUL -w "inexistente: %{http_code}`n" http://localhost:8080/no-existe.html | Tee-Object -Append "$out\07_accesos.txt"

(Stamp "docker logs") | Tee-Object "$out\08_logs.txt"
docker logs $c 2>&1 | Tee-Object -Append "$out\08_logs.txt"

Write-Host "`nListo. Revisa la carpeta evidencias\ y saca los pantallazos."
Write-Host "Para cerrar: docker compose down"
