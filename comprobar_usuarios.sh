#!/bin/bash

LOG="/var/log/tareas.log"

echo "$(date) - Comprobando usuarios conectados" >> "$LOG"

if [ -z "$(who)" ]; then
    echo "$(date) - No hay usuarios conectados. Apagando sistema" >> "$LOG"
    /sbin/shutdown -h now >> "$LOG" 2>&1
else
    echo "$(date) - Hay usuarios conectados. No se apaga" >> "$LOG"
    who >> "$LOG"
fi
