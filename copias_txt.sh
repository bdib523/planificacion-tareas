#!/bin/bash

LOG="/var/log/tareas.log"
LISTA="/opt/scripts/usuarios_ficheros.txt"
FECHA=$(date +%Y-%m-%d)

exec >> "$LOG" 2>&1

echo "========================================"
echo "$(date) - Inicio de copia de ficheros TXT"

while IFS=: read -r USUARIO DESTINO; do

    # Ignorar líneas vacías
    [ -z "$USUARIO" ] && continue

    echo "Comprobando usuario: $USUARIO"

    # Comprobar si existe el usuario
    if id "$USUARIO" > /dev/null 2>&1; then

        # Obtener el directorio personal
        HOME_USUARIO=$(getent passwd "$USUARIO" | cut -d: -f6)

        echo "Directorio personal: $HOME_USUARIO"

        if [ ! -d "$HOME_USUARIO" ]; then
            echo "El directorio personal no existe"
            continue
        fi

        mkdir -p "$DESTINO"

        # Buscar ficheros TXT modificados en los últimos 30 días
        while IFS= read -r -d '' FICHERO; do

            # Mantener la estructura de subdirectorios
            RELATIVO="${FICHERO#"$HOME_USUARIO"/}"
            FICHERO_DESTINO="$DESTINO/$RELATIVO"

            mkdir -p "$(dirname "$FICHERO_DESTINO")"

            # Copiar si no existe o es más reciente
            if [ ! -e "$FICHERO_DESTINO" ] || \
               [ "$FICHERO" -nt "$FICHERO_DESTINO" ]; then

                cp -pv "$FICHERO" "$FICHERO_DESTINO"
            else
                echo "No se necesita actualizar: $FICHERO"
            fi

        done < <(find "$HOME_USUARIO" -type f \
                  -name "*.txt" -mtime -30 -print0)

        # Crear el archivo TAR fuera del directorio copiado
        tar -cvf "${DESTINO%/}_${FECHA}.tar" \
            -C "$(dirname "$DESTINO")" \
            "$(basename "$DESTINO")"

        echo "Resultado de la creación del TAR: $?"

    else
        echo "El usuario $USUARIO no existe"
    fi

done < "$LISTA"

echo "$(date) - Fin de la copia"
