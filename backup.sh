#!/bin/bash

# =========================
# DETENER SI HAY ERROR
# =========================

set -e

# =========================
# CONFIGURACIÓN
# =========================

DB_USER="root"
DB_PASSWORD="165621"
DB_NAME="laravel"

BACKUP_DIR="/home/nova/backups"
LOG_DIR="/home/nova/backups/logs"

DATE=$(date +%Y-%m-%d_%H-%M-%S)

BACKUP_FILE="$BACKUP_DIR/$DB_NAME-$DATE.sql"
COMPRESSED_FILE="$BACKUP_FILE.gz"

LOG_FILE="$LOG_DIR/backup-$DATE.log"

# =========================
# CREAR CARPETAS
# =========================

mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

# =========================
# INICIO
# =========================

echo "=====================================" >> "$LOG_FILE"
echo "INICIO DEL RESPALDO: $(date)" >> "$LOG_FILE"
echo "=====================================" >> "$LOG_FILE"

echo "SCRIPT INICIADO"

# =========================
# VALIDAR CONEXIÓN
# =========================

/usr/bin/mysql -u $DB_USER -p$DB_PASSWORD -e "USE $DB_NAME;" 2>/dev/null

if [ $? -ne 0 ]; then
    echo "[ERROR] No se pudo conectar a MariaDB o la BD no existe." >> "$LOG_FILE"
    echo "ERROR DE CONEXIÓN"
    exit 1
fi

echo "[OK] Conexión exitosa." >> "$LOG_FILE"

# =========================
# CREAR RESPALDO
# =========================

echo "[INFO] Creando respaldo..." >> "$LOG_FILE"

echo "CREANDO BACKUP..."

/usr/bin/mysqldump -u $DB_USER -p$DB_PASSWORD $DB_NAME > "$BACKUP_FILE"

if [ $? -ne 0 ]; then
    echo "[ERROR] Falló el respaldo." >> "$LOG_FILE"
    echo "ERROR EN BACKUP"
    exit 1
fi

echo "[OK] Respaldo creado." >> "$LOG_FILE"

# =========================
# COMPRIMIR
# =========================

echo "[INFO] Comprimiendo respaldo..." >> "$LOG_FILE"

gzip "$BACKUP_FILE"

if [ $? -ne 0 ]; then
    echo "[ERROR] Error al comprimir." >> "$LOG_FILE"
    echo "ERROR AL COMPRIMIR"
    exit 1
fi

echo "[OK] Respaldo comprimido: $COMPRESSED_FILE" >> "$LOG_FILE"

# =========================
# ELIMINAR RESPALDOS VIEJOS
# =========================

echo "[INFO] Eliminando respaldos antiguos..." >> "$LOG_FILE"

find "$BACKUP_DIR" -type f -name "*.gz" -mtime +7 -exec rm {} \;

echo "[OK] Limpieza completada." >> "$LOG_FILE"

# =========================
# FINALIZAR
# =========================

echo "=====================================" >> "$LOG_FILE"
echo "RESPALDO FINALIZADO: $(date)" >> "$LOG_FILE"
echo "=====================================" >> "$LOG_FILE"

echo "RESPALDO COMPLETADO"

echo "Respaldo completado correctamente."