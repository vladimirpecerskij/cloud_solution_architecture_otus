# Итоговая проектная работа: Отказоустойчивая трёхзвенная облачная архитектура

**Тема проекта:** Проектирование, развёртывание и оперативное сопровождение отказоустойчивой трёхзвенной веб-платформы в Yandex Cloud по принципам *Well-Architected Framework*.

---

## 1. Цели проекта и архитектурные требования
* **Отказоустойчивость (Reliability):** Исключение единой точки отказа (SPOF) за счёт размещения всех слоёв в двух зонах доступности (`ru-central1-a` и `ru-central1-d`).
* **Эластичность (Performance Efficiency):** Горизонтальное масштабирование (`Auto-Scaling`) по загрузке CPU (`70%`) и интенсивности запросов (`500 RPS`).
* **Безопасность и управление (Security & Governance):** Разделение прав по трём функциональным аккаунтам/каталогам, сетевая сегментация (Public / Private App / Private DB) и фильтрация трафика через `Security Groups`.
* **Операционная зрелость (Operational Excellence):** Декларативный код (`Terraform`) и регламенты реагирования (`Runbook`, `Gamebook`, `Playbook`).

---

## 2. Структура организации (Account & Folder Hierarchy)

```mermaid
flowchart TB
    Org["Yandex Cloud Organization"] --> Cloud["Cloud: OTUS Enterprise Platform"]

    Cloud --> Core["1. Базовый аккаунт / каталог<br/>(otus-final-core-security)"]
    Cloud --> Infra["2. Инфраструктурный аккаунт / каталог<br/>(otus-final-infra-prod)"]
    Cloud --> Ops["3. Операционный аккаунт / каталог<br/>(otus-final-ops-monitoring)"]

    Core --- Core_D["• Централизованный биллинг и бюджеты<br/>• Audit Trails + S3 хранилище логов<br/>• Управление IAM-политиками"]
    Infra --- Infra_D["• Сетевая инфраструктура (VPC, Subnets, NAT, SG)<br/>• Вычислительная инфраструктура (ALB, IG, PostgreSQL)"]
    Ops --- Ops_D["• Yandex Monitoring, дашборды и алерты<br/>• Cloud Logging<br/>• Автоматизация Runbook и Playbook"]
```

---

## 3. Единая архитектура сетевой и вычислительной инфраструктуры

```mermaid
flowchart TB
    Users(("Пользователи<br/>HTTPS :443")) --> DNS["Cloud DNS<br/>(app.otus-project.ru)"]
    DNS --> ALB["Application Load Balancer<br/>(Multi-AZ: Public Subnets)"]

    subgraph VPC ["VPC: otus-final-vpc (10.50.0.0/16)"]
        subgraph AZ_A ["Зона доступности ru-central1-a"]
            PubA["Public Subnet A<br/>10.50.1.0/24"]
            AppA["Private App Subnet A<br/>10.50.11.0/24<br/>[Instance Group VM]"]
            DBA["Private DB Subnet A<br/>10.50.21.0/24<br/>[PostgreSQL Master]"]
        end

        subgraph AZ_D ["Зона доступности ru-central1-d"]
            PubD["Public Subnet D<br/>10.50.2.0/24"]
            AppD["Private App Subnet D<br/>10.50.12.0/24<br/>[Instance Group VM]"]
            DBD["Private DB Subnet D<br/>10.50.22.0/24<br/>[PostgreSQL Replica]"]
        end

        NAT["NAT Gateway<br/>(Outbound Internet)"]
    end

    ALB --> AppA
    ALB --> AppD
    AppA --> DBA
    AppD --> DBA
    DBA -. "Синхронная репликация" .-> DBD
    AppA --> NAT
    AppD --> NAT
```

### Таблица IP-адресации, маршрутизации и Security Groups

| Сегмент сети | Подсеть | Зона | CIDR | Маршрутизация | Правила безопасности |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **Public Tier** | `otus-final-public-a` / `d` | `a` / `d` | `10.50.1.0/24`, `10.50.2.0/24` | Internet Gateway | Ingress TCP `80, 443` из `0.0.0.0/0` |
| **App Tier** | `otus-final-app-private-a` / `d` | `a` / `d` | `10.50.11.0/24`, `10.50.12.0/24` | `0.0.0.0/0 -> NAT Gateway` | Ingress TCP `8080` только от ALB |
| **DB Tier** | `otus-final-db-private-a` / `d` | `a` / `d` | `10.50.21.0/24`, `10.50.22.0/24` | `0.0.0.0/0 -> NAT Gateway` | Ingress TCP `6432` только от App Tier |

---

## 4. Правила авто-масштабирования (Auto-Scaling Policy)
* **Метрики:** утилизация процессора (`CPU Utilization`) и интенсивность запросов (`app.requests_per_second`).
* **Пороговые значения:** целевая загрузка CPU — **`70%`**, целевой поток запросов — **`500 RPS`** на узел.
* **Правила:** минимум `1` ВМ на зону (итого `2`), максимум `6` ВМ, окно измерения `60 с`, стабилизация перед сжатием `120 с`.

---

## 5. Артефакты проекта в репозитории
* **Terraform IaC (`terraform/`):** [`versions.tf`](terraform/versions.tf), [`variables.tf`](terraform/variables.tf), [`org_iam.tf`](terraform/org_iam.tf), [`network.tf`](terraform/network.tf), [`compute.tf`](terraform/compute.tf).
* **Оперативное сопровождение (`runbooks/`):**
  * [`runbooks/runbook_manual_scale.md`](runbooks/runbook_manual_scale.md) — ручное масштабирование при всплеске трафика.
  * [`runbooks/gamebook_traffic_spike.md`](runbooks/gamebook_traffic_spike.md) — сценарий нагрузочных учений и проверки runbook.
  * [`runbooks/playbook_dr_failover.md`](runbooks/playbook_dr_failover.md) — аварийное переключение в резервный регион.

---

## 6. Выводы
Спроектированная архитектура обеспечивает непрерывность бизнеса за счёт дублирования слоёв в двух зонах доступности, эластичность при пиковых нагрузках благодаря гибридному Auto-Scaling, сетевую изоляцию баз данных и предсказуемое время восстановления при сбоях.
