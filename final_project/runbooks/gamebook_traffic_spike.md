# Gamebook: Учения по непрогнозируемому росту трафика

**Цель:** Проверить срабатывание Auto-Scaling (`CPU > 70%` или `RPS > 500`) и отработать действия инженера по Runbook.

## Сценарий учений
1. Зафиксировать исходное количество ВМ (`initial_size = 2`):
   ```bash
   yc compute instance-group list-instances otus-final-app-ig
   ```
2. Подать ступенчатую нагрузку с нагрузочной ВМ (`jumphost`):
   ```bash
   hey -z 5m -c 100 -q 40 http://<ALB_PUBLIC_IP>/
   ```
3. Проверить автоматическое расширение до 6 узлов и при превышении порога применить `runbook_manual_scale.md`.
