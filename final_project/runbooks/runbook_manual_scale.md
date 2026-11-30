# Runbook: Ручное масштабирование при аномальном росте трафика

**Триггер:** Алерт в Yandex Monitoring `ALB_RPS > 3000` или достижение потолка `max_size = 6` в `Instance Group` (`otus-final-app-ig`).

## Шаги выполнения
1. Проверить текущее состояние группы:
   ```bash
   yc compute instance-group list-instances otus-final-app-ig
   ```
2. Увеличить верхний лимит до 10 инстансов и базовый размер до 8:
   ```bash
   yc compute instance-group update otus-final-app-ig \
     --auto-scale-max-size 10 \
     --auto-scale-initial-size 8
   ```
3. Убедиться в Yandex Monitoring, что 99-й перцентиль задержки вернулся в границы SLA (`< 200 мс`).
4. После спада нагрузки вернуть штатные значения через `terraform apply`.
