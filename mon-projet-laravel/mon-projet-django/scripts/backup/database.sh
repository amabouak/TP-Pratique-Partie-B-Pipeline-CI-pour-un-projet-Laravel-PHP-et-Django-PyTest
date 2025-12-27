#!/bin/bash
# scripts/backup/database.sh

BACKUP_DIR="/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
FILENAME="backup_${TIMESTAMP}.sql.gz"
RETENTION_DAYS=30

# Sauvegarde MySQL
mysqldump -h $DB_HOST -u $DB_USER -p$DB_PASS --all-databases \
    --single-transaction \
    --routines \
    --triggers \
    --events \
    | gzip > "${BACKUP_DIR}/${FILENAME}"

# Vérification
if [ $? -eq 0 ]; then
    echo "✅ Sauvegarde réussie: ${FILENAME}"
    
    # Nettoyage des anciennes sauvegardes
    find $BACKUP_DIR -name "backup_*.sql.gz" -mtime +$RETENTION_DAYS -delete
    
    # Synchronisation avec S3 (optionnel)
    if [ -n "$AWS_ACCESS_KEY_ID" ]; then
        aws s3 cp "${BACKUP_DIR}/${FILENAME}" "s3://${S3_BUCKET}/backups/${FILENAME}"
    fi
else
    echo "❌ Échec de la sauvegarde"
    exit 1
fi
