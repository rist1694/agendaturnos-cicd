#!/usr/bin/env bash
# Version Linux/macOS/Git Bash de scripts/evidencias.ps1
c=agendaturnos-web; out=evidencias; mkdir -p $out
s(){ echo "=== $1 | $(date '+%F %T') ==="; }
docker compose down >/dev/null 2>&1
{ s "docker compose up -d"; docker compose up -d --build 2>&1; } | tee $out/01_compose_up.txt
sleep 12
{ s "docker compose ps"; docker compose ps; } | tee $out/02_compose_ps.txt
{ s "verificacion.html"; curl -i http://localhost:8080/verificacion.html; } | tee $out/03_verificacion.txt
{ s "docker stats 1 - recien iniciado"; docker stats --no-stream $c; } | tee $out/04_stats_1.txt
for i in $(seq 13); do curl -s -o /dev/null http://localhost:8080/; done
for i in $(seq 12); do curl -s -o /dev/null http://localhost:8080/verificacion.html; done
{ s "docker stats 2 - despues de 25 solicitudes"; docker stats --no-stream $c; } | tee $out/05_stats_2.txt
sleep 60
{ s "docker stats 3 - tras 60 s sin solicitudes"; docker stats --no-stream $c; } | tee $out/06_stats_3.txt
{ curl -s -o /dev/null -w "principal: %{http_code}\n" http://localhost:8080/
  curl -s -o /dev/null -w "verificacion: %{http_code}\n" http://localhost:8080/verificacion.html
  curl -s -o /dev/null -w "inexistente: %{http_code}\n" http://localhost:8080/no-existe.html; } | tee $out/07_accesos.txt
{ s "docker logs"; docker logs $c 2>&1; } | tee $out/08_logs.txt
