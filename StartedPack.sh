#!/bin/bash

# ==============================================================================
# Script: StartedPack - Kit de Inicio y Optimización para Linux
# Autor:  @NachoUc
# Fecha:  06/10/2025
#
# Descripción:
# Este script automatiza la actualización, limpieza y mantenimiento general
# para sistemas basados en Debian como Ubuntu o Kali Linux.
# ==============================================================================

# --- Configuración de Colores ---
VERDE="\e[32m"
CYAN="\e[36m"
FIN_COLOR="\e[0m"

# --- Funciones ---

# Muestra un encabezado de sección formateado.
print_header() {
    echo -e "\n${CYAN}==============================================${FIN_COLOR}"
    echo -e "${CYAN}  $1"
    echo -e "${CYAN}==============================================${FIN_COLOR}"
}

# --- Inicio del Script Principal ---

# 1. Comprobar privilegios de superusuario.
if [ "$(id -u)" -ne 0 ]; then
  echo "Error: Este script necesita ejecutarse con privilegios de superusuario."
  echo "Por favor, ejecútalo con: sudo ./optimizar.sh"
  exit 1
fi

# 2. Actualización del sistema.
print_header "Paso 1: Actualizando lista de paquetes y sistema"
apt update && apt upgrade -y

# 3. Limpieza de paquetes y dependencias.
print_header "Paso 2: Limpiando paquetes obsoletos y dependencias"
apt autoremove -y
apt autoclean
apt clean

# 4. Limpieza de caché de miniaturas para todos los usuarios.
print_header "Paso 3: Limpiando caché de miniaturas de los usuarios"
# Busca usuarios con un ID mayor o igual a 1000 (usuarios estándar).
for user in $(getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}'); do
    echo "-> Verificando para el usuario: $user"
    if [ -d "/home/$user/.cache/thumbnails" ]; then
        # Limpia el directorio sin borrar el propio directorio.
        rm -rf /home/$user/.cache/thumbnails/*
        echo -e "   ${VERDE}Caché de miniaturas de '$user' limpiado.${FIN_COLOR}"
    else
        echo "   El directorio de miniaturas para '$user' no existe."
    fi
done

# 5. Reporte final del estado del sistema.
print_header "Paso 4: Generando reporte rápido del sistema"

echo -e "${CYAN}Uso de disco:${FIN_COLOR}"
df -h | grep --color=never -E "^/dev/|Filesystem"

echo -e "\n${CYAN}Uso de memoria RAM:${FIN_COLOR}"
free -h

echo -e "\n${CYAN}Análisis del arranque (Top 5 servicios más lentos):${FIN_COLOR}"
systemd-analyze blame | head -n 5

# --- Mensaje de Finalización ---
echo -e "\n${VERDE}==============================================${FIN_COLOR}"
echo -e "${VERDE}  Optimización completada con StartedPack ✨"
echo -e "${VERDE}  Script por @NachoUc"
echo -e "${VERDE}==============================================${FIN_COLOR}\n"
