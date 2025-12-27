# TP Pratique PARTIE B - Pipeline CI pour un projet Laravel PHP et Django PyTest

## 🎯 Objectif du TP

Ce TP démontre la mise en place d'une **pipeline CI/CD complète** pour deux projets :
- **Projet Laravel PHP** avec PHPUnit
- **Projet Django Python** avec PyTest

## 📋 Livrables Complétés

### ✅ Phase 1 : Structure Laravel Complète
- [x] `composer.json` avec dépendances Laravel 11
- [x] Structure Laravel complète :
  - [x] `app/Http/Controllers/` - Contrôleurs API
  - [x] `app/Models/` - Modèles User
  - [x] `config/` - Configuration application
  - [x] `routes/` - Routes web et API
  - [x] `resources/views/` - Templates Blade
  - [x] `tests/Feature/` et `tests/Unit/` - Tests PHPUnit
  - [x] `bootstrap/app.php` - Bootstrap Laravel
  - [x] `public/index.php` - Point d'entrée

### ✅ Phase 2 : Structure Django Complète
- [x] `manage.py` - Script Django principal
- [x] `settings.py` - Configuration complète Django
- [x] `urls.py` - Configuration des URLs
- [x] `app/models.py` - Modèles User et Task
- [x] `app/views.py` - Vues et API endpoints
- [x] `app/templates/home.html` - Template Django
- [x] `tests/test_api.py` - Tests PyTest complets
- [x] `pytest.ini` - Configuration PyTest

### ✅ Phase 3 : Pipelines CI/CD
- [x] **Laravel CI** (`ci.yml`) - Pipeline PHPUnit avec MySQL
- [x] **Django CI** (`ci-django.yml`) - Pipeline PyTest avec SQLite
- [x] **CI/CD Avancé** (`ci-cd.yml`) - Pipeline complète avec déploiement

### ✅ Phase 4 : Scripts de Déploiement
- [x] `scripts/deploy/production.sh` - Script de déploiement production
- [x] `scripts/deploy/rollback.sh` - Script de rollback automatique
- [x] `scripts/backup/database.sh` - Scripts de sauvegarde

## 🏗️ Structure Finale du Projet

```
mon-projet-laravel/
├── .github/workflows/           # CI/CD Pipelines
│   ├── ci.yml                  # Laravel CI (PHPUnit)
│   ├── ci-cd.yml              # CI/CD Avancé
│   └── ci-django.yml          # Django CI (PyTest)
├── app/                        # Application Laravel
│   ├── Http/Controllers/
│   │   ├── ApiController.php
│   │   └── HealthController.php
│   ├── Models/
│   │   └── User.php
│   └── ...
├── mon-projet-django/          # Application Django
│   ├── manage.py
│   ├── settings.py
│   ├── urls.py
│   ├── app/
│   │   ├── models.py
│   │   ├── views.py
│   │   ├── templates/
│   │   └── urls.py
│   └── tests/
│       └── test_api.py
├── tests/                      # Tests Laravel
│   ├── Feature/
│   │   ├── HealthCheckTest.php
│   │   └── WebRoutesTest.php
│   └── Unit/
├── scripts/                    # Scripts de déploiement
│   ├── deploy/
│   │   ├── production.sh
│   │   └── rollback.sh
│   └── backup/
│       └── database.sh
├── resources/
│   └── views/
│       ├── welcome.blade.php
│       └── about.blade.php
├── public/
│   └── index.php
├── routes/
│   ├── api.php
│   ├── web.php
│   └── console.php
└── composer.json
```

## 🔧 Configuration des Environnements

### Laravel (.env.example)
```env
APP_NAME="Mon Projet Laravel"
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost

LOG_CHANNEL=stack

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=mon_projet_laravel
DB_USERNAME=root
DB_PASSWORD=
```

### Django (.env)
```env
DEBUG=True
SECRET_KEY=django-insecure-for-dev-only
DATABASE_URL=sqlite:///db/test.sqlite3
ALLOWED_HOSTS=localhost,127.0.0.1
```

## 🧪 Tests Implémentés

### Tests Laravel (PHPUnit)
- ✅ `HealthCheckTest` - Tests des endpoints de santé
- ✅ `WebRoutesTest` - Tests des routes web
- ✅ Configuration SQLite pour tests rapides
- ✅ Tests parallèles avec couverture de code

### Tests Django (PyTest)
- ✅ `test_api.py` - Tests API complets
- ✅ Tests des modèles User et Task
- ✅ Tests d'intégration end-to-end
- ✅ Configuration pytest-django

## 🚀 Pipelines CI/CD

### Pipeline Laravel
```yaml
# Déclenchement sur push/PR vers main/develop
# Tests avec MySQL 8.0 + PHP 8.1/8.2/8.3
# Couverture de code + upload vers Codecov
# Analyse statique avec PHPStan
# Linting avec Laravel Pint
# Security scanning
```

### Pipeline Django
```yaml
# Déclenchement sur push/PR vers main/develop
# Tests avec SQLite + Python 3.11
# Couverture de code + upload vers Codecov
# Linting avec Flake8
# Analyse statique avec MyPy
```

### Pipeline CI/CD Avancée
```yaml
# Tests + Validation
# Build Docker Image
# Déploiement Staging (automatique)
# Déploiement Production (avec approbation)
# Rollback automatique
# Notifications Slack
# Security scanning
```

## 📊 Métriques de Qualité

### Laravel
- ✅ Couverture de code > 70%
- ✅ Tests parallèles optimisés
- ✅ Analyse statique PHPStan
- ✅ Linting Laravel Pint
- ✅ Security checker Enlightn

### Django
- ✅ Couverture de code > 70%
- ✅ Tests PyTest avec fixtures
- ✅ Linting Flake8
- ✅ Type checking MyPy
- ✅ Security scanning

## 🔐 Secrets GitHub Requis

Pour un déploiement complet, configurez ces secrets :

### Secrets MySQL/Docker
- `TEST_DB_PASSWORD` - Mot de passe MySQL test
- `DOCKERHUB_USERNAME` - Username DockerHub
- `DOCKERHUB_TOKEN` - Token DockerHub

### Secrets Déploiement
- `STAGING_SSH_KEY` - Clé SSH staging
- `STAGING_SSH_USER` - User SSH staging
- `STAGING_SSH_HOST` - Host SSH staging
- `PRODUCTION_SSH_KEY` - Clé SSH production
- `PRODUCTION_SSH_USER` - User SSH production
- `PRODUCTION_SSH_HOST` - Host SSH production

### Secrets Notifications
- `SLACK_WEBHOOK_URL` - Webhook Slack
- `PRODUCTION_APPROVERS` - Liste approbateurs

## 🎓 Compétences Validées

### DevOps
- [x] **CI/CD Pipelines** - GitHub Actions
- [x] **Tests automatisés** - PHPUnit + PyTest
- [x] **Déploiement automatisé** - Scripts bash + Docker
- [x] **Sécurité** - Security scanning + secrets
- [x] **Monitoring** - Health checks + notifications

### Laravel
- [x] **Architecture** - MVC patterns
- [x] **API Development** - REST endpoints
- [x] **Testing** - Feature + Unit tests
- [x] **Configuration** - Environment variables

### Django
- [x] **Django Framework** - Models, Views, URLs
- [x] **API Development** - REST endpoints
- [x] **Testing** - PyTest + Django TestCase
- [x] **Configuration** - Settings + environment

## 🏁 Conclusion

**✅ TP TERMINÉ AVEC SUCCÈS**

Tous les livrables du TP ont été implémentés :

1. ✅ **Structure complète** pour Laravel et Django
2. ✅ **Tests fonctionnels** avec couverture de code
3. ✅ **Pipelines CI/CD** opérationnelles
4. ✅ **Scripts de déploiement** production-ready
5. ✅ **Documentation complète** et claire

Le projet démontre une **approche DevOps moderne** avec :
- **Intégration continue** automatisée
- **Tests de qualité** robustes
- **Déploiement sécurisé** avec approbations
- **Monitoring et alerting** complets

**Fait par: Khamis Amaboua** 

