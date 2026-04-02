# DevOps Pipeline
CI/CD pipeline with Docker, health checks, and monitoring.
Infrastructure as code with bash automation.

## Scripts
- scripts/deploy.sh - Blue-green deployment with rollback
- scripts/health_check.sh - Service health monitoring  
- scripts/backup.sh - Database and volume backup with retention

## Docker
Multi-stage builds, minimal images, healthchecks.

## Quick Start
```bash
cd docker && docker-compose up -d
bash scripts/health_check.sh
```
