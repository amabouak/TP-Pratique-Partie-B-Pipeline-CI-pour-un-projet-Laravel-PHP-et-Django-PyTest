#!/bin/bash
# scripts/deploy/rollback.sh

set -e

echo "🔙 Démarrage du rollback..."

# 1. Identifier la version précédente
PREVIOUS_VERSION=$(docker images --filter "reference=username/app" --format "{{.Tag}}" | grep -v latest | sort -r | head -2 | tail -1)

if [ -z "$PREVIOUS_VERSION" ]; then
    echo "❌ Aucune version précédente trouvée"
    exit 1
fi

echo "Rollback vers la version: $PREVIOUS_VERSION"

# 2. Arrêter le conteneur actuel
docker-compose down

# 3. Pull l'ancienne version
docker pull username/app:$PREVIOUS_VERSION

# 4. Mettre à jour docker-compose.yml
sed -i "s/image: username\/app:.*/image: username\/app:$PREVIOUS_VERSION/" docker-compose.yml

# 5. Redémarrer
docker-compose up -d

# 6. Rollback de la base de données
LAST_BACKUP=$(ls -t /backups/*.sql.gz | head -1)
if [ -n "$LAST_BACKUP" ]; then
    echo "Restoration de la base de données..."
    zcat $LAST_BACKUP | mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME
fi

echo "✅ Rollback terminé avec succès"
