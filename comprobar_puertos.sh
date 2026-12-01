#!/bin/bash

LOG="/var/log/tareas.log"
LISTA="/opt/scripts/ips_locales.txt"
FECHA=$(date +%Y-%m-%d)
INFORME="/var/log/informe_puertos_${FECHA}.txt"

exec >> "$LOG" 2>&1

echo "========================================"
echo "$(date) - Inicio del análisis de puertos"

echo "INFORME DE PUERTOS" > "$INFORME"
echo "Fecha: $(date)" >> "$INFORME"

while IFS= read -r IP || [ -n "$IP" ]; do

    [ -z "$IP" ] && continue

    echo "$(date) - Analizando IP: $IP"

    echo "========================================" >> "$INFORME"
    echo "Equipo: $IP" >> "$INFORME"

    # Comprobar todos los puertos TCP
    RESULTADO=$(nmap -sT -p 1-65535 --open "$IP" 2>> "$LOG")

    echo "$RESULTADO" >> "$INFORME"
    echo "$RESULTADO" >> "$LOG"

    # Comprobar si el puerto 22 está abierto
    if echo "$RESULTADO" | grep -qE '^22/tcp[[:space:]]+open'; then

        echo "MUY PELIGROSO: Puerto 22 abierto" >> "$INFORME"
        echo "MUY PELIGROSO: Puerto 22 abierto en $IP" >> "$LOG"

    fi

done < "$LISTA"

echo "$(date) - Fin del análisis"
echo "Informe generado: $INFORME"
