# Домашнее задание №11: Dashboard расходов и автоматизация контроля бюджета (Cost Optimization)

**Цель работы:** Настроить визуальное отображение текущих расходов на использование облачной инфраструктуры в Yandex Cloud (DataLens / Yandex Cloud Billing) и изучить механизмы контроля затрат с помощью бюджетов и бессерверных триггеров Cloud Functions.

---

## 1. Ссылка на дашборд расходов

* **Публичный дашборд Yandex DataLens (`Yandex Cloud Billing Dashboard`):** [Открыть дашборд расходов](https://datalens.ru/embeds/dash#dl_embed_token=eyJhbGciOiJQUzI1NiIsInR5cCI6IkpXVCIsImtpZCI6InI3bjQ4MTkza2N3OGEifQ.eyJlbWJlZElkIjoiczhvNTkzb3owMjI2YiIsInNoYXJpbmdJZCI6ImwxaHkyd2lyc2dxODQiLCJkbEVtYmVkU2VydmljZSI6IllDX0RBVEFMRU5TX0VNQkVERElOR19TRVJWSUNFX01BUksiLCJpYXQiOjE3OTYwNDM3OTUsImV4cCI6MTc5NjEzMDE5NSwicGFyYW1zIjp7fX0.jaguIhH82Ni4Em2OKjL-ACYPv8eW3jiWd9Pyg175lOwcwoU9RjpECnoOtHua1fDH73PtuzrEqQoSgbPlGoYNMVByWj3HpJ9_JIg9LYd4m1nXyA22EqhlAVSxZIihzfkBCSISfbnk0nG5MIQVkaAUJNEUUHkThmseNRkA_pmyhgit9Y3czKpL9D4o2CsKTrurue7Mqmeh1EsmJ6JKkj7PINn1ZIJuA-LxV9ShsZPBaqlKAMX4CQma6NeI6_BqAGAEPRs_sM91s-hjbdOJMQwp1JffF30qu3R64bi80qGj-4sTgZFBPIW5Xv6bfIokj-biho6805NMZofvpGmUzJPAWg)

> 📸 *[Скриншот: дашборд расходов по сервисам в Yandex DataLens / Yandex Cloud Billing]*
> <!-- ![Billing Dashboard](screenshots/01_billing_dashboard.png) -->

---

## 2. Настройка визуализации расходов в Yandex Cloud

1. Подключён коннектор **Yandex Cloud Billing** в сервисе **Yandex DataLens** к платёжному аккаунту облака `b1guapctjkvac9h6i72h`.
2. Автоматически развёрнут аналитический комплект **Yandex Cloud Billing Dashboard**, включающий:
   * Общую структуру расходов по сервисам (`Compute Cloud`, `Managed Service for Kubernetes`, `Object Storage`, `Container Registry`, `Serverless`, `VPC`).
   * Динамику ежедневного потребления и детализацию по SKU и ресурсам.
3. Настроен публичный доступ по токен-ссылке (`Embed / Share`) для просмотра дашборда.

---

## 3. Архитектура автоматического контроля бюджета (Cloud Functions + Budget Trigger)

Для проактивного предотвращения перерасхода средств по сценарию Yandex Cloud (*Cost Optimization*) используется связка **Бюджет -> Триггер -> Cloud Functions**:

```text
Yandex Cloud Billing (Бюджет: порог потребления)
          │
          ▼ (событие превышения порога)
Serverless Trigger (billing-budget)
          │
          ▼
Cloud Function (function-for-budget, Go)
          │
          ▼
Compute Cloud API (остановка ВМ с меткой target-for-stop=true)
```

1. **Сервисный аккаунт:** `service-account-for-budget` с ролями `compute.admin`, `iam.serviceAccounts.user` и `functions.functionInvoker`.
2. **Функция Cloud Functions:** `function-for-budget` (среда выполнения Go, точка входа `index.StopComputeInstances`), принимающая `FOLDER_ID` и `TAG=target-for-stop`.
3. **Бюджет и триггер:** уведомление о потреблении в Yandex Cloud Billing связано с триггером `yc serverless trigger create billing-budget`, который при достижении порогового значения останавливает некритичные/тестовые ВМ (`target-for-stop=true`), не затрагивая продуктивные узлы (`target-for-stop=false`).

---

## 4. Вывод

В ходе работы настроена прозрачная визуализация облачных расходов в **Yandex DataLens** на базе данных биллинга, а также проработан механизм автоматического управления затратами (FinOps) с помощью триггеров бюджета и бессерверных функций.
