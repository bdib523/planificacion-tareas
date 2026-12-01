
#!/bin/bash

LOG="/var/log/tareas.log"
ANTERIORES="/opt/scripts/usuarios_anteriores.txt"
ACTUALES=$(mktemp)
DESTINO="/var/backups/usuarios"

exec >> "$LOG" 2>&1

echo "========================================"
echo "$(date) - Comprobando nuevos usuarios"

mkdir -p "$DESTINO"

# Obtener los usuarios normales del sistema
awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' \
    /etc/passwd | sort > "$ACTUALES"

# Comparar las dos listas
NUEVOS=$(comm -13 "$ANTERIORES" "$ACTUALES")

if [ -z "$NUEVOS" ]; then
    echo "No se han encontrado nuevos usuarios"
else
    for USUARIO in $NUEVOS; do

        echo "Nuevo usuario: $USUARIO"

        # Obtener su directorio personal
        HOME_USUARIO=$(getent passwd "$USUARIO" | cut -d: -f6)

        FECHA=$(date +%Y-%m-%d)

        if [ -d "$HOME_USUARIO" ]; then

            tar -cvf "$DESTINO/${USUARIO}_${FECHA}.tar" \
                -C "$(dirname "$HOME_USUARIO")" \
                "$(basename "$HOME_USUARIO")"

            echo "Resultado de la copia: $?"
        else
            echo "Error: no existe el directorio personal"
        fi

    done
fi

# Actualizar la lista para la siguiente ejecución
cp "$ACTUALES" "$ANTERIORES"

rm -f "$ACTUALES"

echo "$(date) - Fin de la comprobación"
