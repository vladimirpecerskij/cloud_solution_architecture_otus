# Playbook: Аварийное восстановление в резервном регионе (Disaster Recovery)

**Триггер:** Недоступность основного региона (`ru-central1`) более 15 минут. **RTO:** `< 20 мин` | **RPO:** `< 5 мин`.

## Шаги переключения
1. Развернуть инфраструктуру в резервном контуре через Terraform:
   ```bash
   cd final_project/terraform
   terraform workspace new dr-region
   terraform apply -var="project_prefix=otus-final-dr" -auto-approve
   ```
2. Восстановить кластер PostgreSQL из последнего резервного бэкапа:
   ```bash
   LATEST_BACKUP=\$(yc managed-postgresql backup list --cluster-name otus-final-pg-cluster --format json | jq -r '..id')
   yc managed-postgresql cluster restore --name otus-final-pg-dr --backup-id \$LATEST_BACKUP --environment PRODUCTION
   ```
3. Переключить A-запись в Cloud DNS на IP резервного Application Load Balancer:
   ```bash
   yc dns zone replace-records --name otus-prod-zone --record "app.otus-project.ru. 60 A <DR_ALB_IP>"
   ```
