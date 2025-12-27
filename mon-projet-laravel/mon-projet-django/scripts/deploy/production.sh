#!/bin/bash
# scripts/deploy/production.sh

set -e
set -o pipefail

# Configuration
APP_NAME="myapp"
ENVIRONMENT="production"
DOCKER_REGISTRY="docker.io/username"
TIMESTAMP=$(date +%Y%m%d%H%M%S)
BACKUP_DIR="/backup/$TIMESTAMP"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Fonction de log
log() {
    echo -e "${GREEN}[$(date '+%Y-%m-%d %H:%M:%S')] $1${NC}"
}

error() {
    echo -e "${RED}[$(date '+%Y-%m-%d %H:%M:%S')] ERREUR: $1${NC}" >&2
    exit 1
}

# Vérification des prérequis
check_prerequisites() {
    log "Vérification des prérequis..."
    
    # Vérifier Docker
    if ! command -v docker &> /dev/null; then
        error "Docker n'est pas installé"
    fi
    
    # Vérifier Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        error "Docker Compose n'est pas installé"
    fi
    
    # Vérifier les variables d'environnement
    required_vars=("DB_HOST" "DB_USERNAME" "DB_PASSWORD" "DB_DATABASE")
    for var in "${required_vars[@]}"; do
        if [ -z "${!var}" ]; then
            error "Variable $var non définie"
        fi
    done
    
    log "✅ Prérequis validés"
}

# Sauvegarde de la base de données
backup_database() {
    log "Sauvegarde de la base de données..."
    
    mkdir -p $BACKUP_DIR
    
    # Sauvegarde MySQL
    mysqldump -h $DB_HOST \
        -u $DB_USERNAME \
        -p"$DB_PASSWORD" \
        $DB_DATABASE \
        --single-transaction \
        --routines \
        --triggers \
        --hex-blob \
        > "$BACKUP_DIR/database.sql"
    
    # Compresser la sauvegarde
    gzip "$BACKUP_DIR/database.sql"
    
    # Sauvegarde des fichiers uploadés
    if [ -d "storage/app/public" ]; then
        tar -czf "$BACKUP_DIR/storage.tar.gz" storage/app/public
    fi
    
    log "✅ Sauvegarde terminée: $BACKUP_DIR"
}

# Déploiement avec zero downtime
deploy_zero_downtime() {
    log "Démarrage du déploiement zero-downtime..."
    
    # 1. Pull de la nouvelle image
    log "Pull de l'image Docker..."
    docker pull $DOCKER_REGISTRY/$APP_NAME:latest
    
    # 2. Créer le nouveau conteneur
    log "Création du nouveau conteneur..."
    docker create \
        --name ${APP_NAME}_new \
        --network ${APP_NAME}_network \
        --env-file .env.production \
        -v ${APP_NAME}_storage:/app/storage \
        -v ${APP_NAME}_logs:/app/storage/logs \
        --label "traefik.enable=true" \
        --label "traefik.http.routers.${APP_NAME}_new.rule=Host(\`${DOMAIN}\`)" \
        --label "traefik.http.services.${APP_NAME}_new.loadbalancer.server.port=80" \
        $DOCKER_REGISTRY/$APP_NAME:latest
    
    # 3. Démarrer le nouveau conteneur
    log "Démarrage du nouveau conteneur..."
    docker start ${APP_NAME}_new
    
    # 4. Attendre que le conteneur soit healthy
    log "Attente du démarrage..."
    for i in {1..30}; do
        if docker inspect --format='{{.State.Health.Status}}' ${APP_NAME}_new | grep -q healthy; then
            log "✅ Nouveau conteneur healthy"
            break
        fi
        sleep 2
    done
    
    # 5. Mettre à jour Traefik
    log "Mise à jour du load balancer..."
    docker service update \
        --label-add "traefik.http.routers.${APP_NAME}.rule=Host(\`${DOMAIN}\`)" \
        --label-add "traefik.http.services.${APP_NAME}.loadbalancer.server.port=80" \
        ${APP_NAME}_new
    
    # 6. Arrêter l'ancien conteneur
    log "Arrêt de l'ancien conteneur..."
    docker stop ${APP_NAME}_old 2>/dev/null || true
    docker rm ${APP_NAME}_old 2>/dev/null || true
    
    # 7. Renommer les conteneurs
    docker rename ${APP_NAME} ${APP_NAME}_old 2>/dev/null || true
    docker rename ${APP_NAME}_new ${APP_NAME}
    
    # 8. Nettoyage
    log "Nettoyage..."
    docker system prune -af --filter "until=24h"
    
    log "🚀 Déploiement terminé avec succès"
}

# Exécution des migrations
run_migrations() {
    log "Exécution des migrations..."
    
    # Attendre que la base de données soit prête
    for i in {1..10}; do
        if docker exec ${APP_NAME} php artisan migrate:status --quiet; then
            break
        fi
        sleep 5
    done
    
    # Exécuter les migrations
    docker exec ${APP_NAME} php artisan migrate --force
    
    # Clear cache
    docker exec ${APP_NAME} php artisan optimize:clear
    docker exec ${APP_NAME} php artisan config:cache
    docker exec ${APP_NAME} php artisan route:cache
    docker exec ${APP_NAME} php artisan view:cache
    
    log "✅ Migrations terminées"
}

# Tests post-déploiement
post_deployment_tests() {
    log "Tests post-déploiement..."
    
    # Test de santé
    if ! curl -f -s http://localhost/health; then
        error "Le test de santé a échoué"
    fi
    
    # Test de la base de données
    if ! docker exec ${APP_NAME} php artisan db:check; then
        error "La connexion à la base de données a échoué"
    fi
    
    # Test des queues
    if ! docker exec ${APP_NAME} php artisan queue:check; then
        error "Les queues ne fonctionnent pas"
    fi
    
    log "✅ Tous les tests passent"
}

# Fonction principale
main() {
    log "🚀 Déploiement sur $ENVIRONMENT"
    
    # Charger les variables d'environnement
    if [ -f ".env.production" ]; then
        set -a
        source .env.production
        set +a
    fi
    
    check_prerequisites
    backup_database
    deploy_zero_downtime
    run_migrations
    post_deployment_tests
    
    log "🎉 Déploiement réussi!"
    
    # Notification
    send_notification "success"
}

# Envoi de notification
send_notification() {
    local status=$1
    local message=""
    
    if [ "$status" = "success" ]; then
        message="✅ Déploiement réussi de $APP_NAME en production"
    else
        message="❌ Échec du déploiement de $APP_NAME en production"
    fi
    
    # Slack
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        curl -X POST -H 'Content-type: application/json' \
            --data "{\"text\":\"$message\"}" \
            $SLACK_WEBHOOK_URL
    fi
    
    # Email
    if [ -n "$ALERT_EMAIL" ]; then
        echo "$message" | mail -s "Déploiement $APP_NAME" "$ALERT_EMAIL"
    fi
}

# Gestion des erreurs
trap 'error "Script interrompu"' INT TERM
trap 'send_notification "failure"' ERR

# Exécution
main "$@"
