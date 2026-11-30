# Домашнее задание №9: Изучение на практике инструментов реакции на инцидент

**Цель работы:** Изучить инструменты мониторинга безопасности и реагирования на инциденты (Incident Response) в Yandex Cloud с точки зрения столпа **«Безопасность» (Security)** Well-Architected Framework: настроить сбор аудит-логов (`Audit Trails`), отследить действия пользователей и IP-адреса источников, выполнить фильтрацию событий и провести сдерживание инцидента (отзыв ключей и прав доступа).

---

## 1. Архитектура и используемые ресурсы

| Компонент | Имя / Идентификатор | Назначение |
| :--- | :--- | :--- |
| **Audit Trail** | `hw9-security-trail` (`cnppovcuhr1sgg1idk8v`) | Сбор всех событий управления (`management events`) облака `b1guapctjkvac9h6i72h` с выгрузкой раз в 60 секунд |
| **Бакет аудит-логов** | `otus-audit-trails-1796041078` | Хранилище Object Storage для JSON-логов Audit Trails |
| **Сервисный аккаунт трейла** | `hw9-trail-sa` (`aje0socjhubmjgbl397u`) | Права `storage.uploader` и `audit-trails.viewer` |
| **Тестовый аккаунт 1 (Alice)** | `hw9-user-alice` (`ajecs1f37vbijs2imhp8`) | Роль `editor`, ключ `ajeca2f0r0o852gmjq94` — имитация легитимной и подозрительной активности (создание бакета `alice-suspicious-bucket-1796041298`) |
| **Тестовый аккаунт 2 (Bob)** | `hw9-user-bob` (`ajedbhr6dbq8oets9c55`) | Роль `viewer`, ключ `ajeqv0kecdag7352bvn7` — имитация попытки несанкционированного создания ВМ (`PERMISSION_DENIED`) |

---

## 2. Настройка Audit Trails и генерация событий

1. Создан бакет `otus-audit-trails-1796041078` и настроен трейл `hw9-security-trail` для сбора всех событий уровня облака:
   ```bash
   yc audit-trails trail create \
     --name hw9-security-trail \
     --folder-id b1gi63p5vpc29cv73nqa \
     --service-account-id aje0socjhubmjgbl397u \
     --destination-bucket otus-audit-trails-1796041078 \
     --destination-bucket-aggregation-period 1m \
     --filter-all-cloud-id b1guapctjkvac9h6i72h
   ```
2. Созданы два аккаунта (`hw9-user-alice` и `hw9-user-bob`), выпущены авторизованные ключи IAM и статические ключи доступа, после чего от их имени выполнены действия в облаке:
   * От имени `hw9-user-alice` создан бакет `alice-suspicious-bucket-1796041298`.
   * От имени `hw9-user-bob` (с правами только на чтение `viewer`) выполнена попытка создания виртуальной машины `bob-unauthorized-vm`.

> 📸 *[Скриншот: активный трейл `hw9-security-trail` в консоли Audit Trails]*
> <!-- ![Audit Trail](screenshots/01_audit_trail.png) -->

---

## 3. Анализ аудит-логов и фильтрация событий

Аудит-логи выгружены из Object Storage и отфильтрованы по идентификаторам субъектов (`authentication.subject_id`) с извлечением времени (`event_time`), типа операции (`event_type`), IP-адреса источника (`request_metadata.remote_address`) и статуса (`event_status`):

```bash
yc storage s3 cp --recursive s3://otus-audit-trails-1796041078/ ./logs/

# Фильтрация действий Alice и Bob
find ./logs -type f -exec cat {} + | jq -c 'select(.authentication.subject_id == "ajecs1f37vbijs2imhp8" or .authentication.subject_id == "ajedbhr6dbq8oets9c55") | {time: .event_time, user: .authentication.subject_id, event: .event_type, ip: .request_metadata.remote_address, status: .event_status}'
```

**Зафиксированные в аудит-логах события:**
* **`ajecs1f37vbijs2imhp8` (`hw9-user-alice`):** зафиксированы операции создания бакета (`CreateBucket` -> `alice-suspicious-bucket-1796041298`, статус `DONE`) с внешнего IP-адреса рабочей станции.
* **`ajedbhr6dbq8oets9c55` (`hw9-user-bob`):** зафиксирована попытка создания инстанса (`CreateInstance` -> `bob-unauthorized-vm`, статус `ERROR` / `PERMISSION_DENIED`) с того же внешнего IP-адреса.

> 📸 *[Скриншот: фильтрация событий по пользователям и IP-адресам в Audit Trails / JSON-логах]*
> <!-- ![Filtered Audit Logs](screenshots/02_filtered_logs.png) -->

---

## 4. Реагирование на инцидент (Containment)

При выявлении несанкционированных действий выполнена изоляция скомпрометированных учётных записей:
1. Удалены все авторизованные (`yc iam key delete`) и статические (`yc iam access-key delete`) ключи доступа пользователей `hw9-user-alice` и `hw9-user-bob`.
2. Отозваны роли доступа (`editor` и `viewer`) на уровне каталога (`yc resource-manager folder remove-access-binding`).
3. Проверено, что последующие запросы с использованием старых ключей отклоняются с ошибкой аутентификации (`Unauthenticated`).

> 📸 *[Скриншот: отзыв ключей доступа, снятие прав и проверка блокировки пользователя]*
> <!-- ![Incident Containment](screenshots/03_block_access.png) -->

---

## 5. Очистка облачных ресурсов

После завершения расследования и снятия скриншотов все тестовые ресурсы (`hw9-security-trail`, бакеты `otus-audit-trails-1796041078` и `alice-suspicious-bucket-1796041298`, сервисные аккаунты `hw9-trail-sa`, `hw9-user-alice`, `hw9-user-bob`, локальные ключи и профили CLI) были полностью удалены.
