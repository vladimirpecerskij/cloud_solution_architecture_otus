# Домашнее задание №13: Развёртывание спроектированной сетевой инфраструктуры (Terraform)

**Цель работы:** Подготовить декларативный шаблон сетевой архитектуры для Cloud Landing Zone (CLZ) с использованием **Terraform** и развернуть спроектированную сеть в Yandex Cloud.

---

## 1. Архитектура сетевой инфраструктуры

Спроектирована двухуровневая сетевая топология (**Hub & Spoke** / разделение на общий контур `Shared Services` и продуктивный контур `Production`) с отказоустойчивостью на уровне двух зон доступности (`ru-central1-a` и `ru-central1-d`):

```mermaid
flowchart TB
    Internet(("Internet"))

    subgraph Shared_VPC ["VPC: otus-net-shared-vpc (10.10.0.0/16)"]
        Sub_SA["Subnet AZ-A<br/>10.10.1.0/24"]
        Sub_SD["Subnet AZ-D<br/>10.10.2.0/24"]
    end

    subgraph Prod_VPC ["VPC: otus-net-prod-vpc (10.30.0.0/16)"]
        NAT["NAT Gateway<br/>(otus-net-prod-nat-gw)"]
        RT["Route Table<br/>(0.0.0.0/0 -> NAT)"]

        subgraph Public_Tier ["Public Tier (Load Balancers / Bastion)"]
            Pub_A["Public Subnet AZ-A<br/>10.30.1.0/24"]
            Pub_D["Public Subnet AZ-D<br/>10.30.2.0/24"]
        end

        subgraph Private_Tier ["Private Tier (App & DB Workloads)"]
            Priv_A["Private Subnet AZ-A<br/>10.30.11.0/24"]
            Priv_D["Private Subnet AZ-D<br/>10.30.12.0/24"]
        end

        SG_Web["Security Group: prod-web-sg<br/>(TCP 80, 443 Ingress)"]
        SG_DB["Security Group: prod-db-sg<br/>(TCP 5432 from Private Subnets)"]
    end

    Internet <--> Public_Tier
    Private_Tier --> RT --> NAT --> Internet
```

---

## 2. Адресный план и сетевые компоненты

| Сеть (VPC) | Подсеть | Зона доступности | CIDR | Маршрутизация / Назначение |
| :--- | :--- | :---: | :---: | :--- |
| `otus-net-shared-vpc` | `otus-net-shared-subnet-a` | `ru-central1-a` | `10.10.1.0/24` | Общие сервисы (CI/CD, мониторинг) |
| `otus-net-shared-vpc` | `otus-net-shared-subnet-d` | `ru-central1-d` | `10.10.2.0/24` | Общие сервисы (резервная зона) |
| `otus-net-prod-vpc` | `otus-net-prod-public-a` | `ru-central1-a` | `10.30.1.0/24` | Публичный сегмент (балансировщики) |
| `otus-net-prod-vpc` | `otus-net-prod-public-d` | `ru-central1-d` | `10.30.2.0/24` | Публичный сегмент (резервная зона) |
| `otus-net-prod-vpc` | `otus-net-prod-private-a` | `ru-central1-a` | `10.30.11.0/24` | Приватный сегмент (приложения и БД), выход через `NAT Gateway` |
| `otus-net-prod-vpc` | `otus-net-prod-private-d` | `ru-central1-d` | `10.30.12.0/24` | Приватный сегмент (приложения и БД), выход через `NAT Gateway` |

### Группы безопасности (Security Groups)
* **`otus-net-prod-web-sg`:** разрешает входящий трафик HTTP (`80`) и HTTPS (`443`) извне и весь исходящий трафик.
* **`otus-net-prod-db-sg`:** разрешает входящие подключения к СУБД PostgreSQL (`5432`) **исключительно из приватных подсетей** (`10.30.11.0/24`, `10.30.12.0/24`).

---

## 3. Структура Terraform-кода и результаты развёртывания

* [`terraform/versions.tf`](terraform/versions.tf) — настройка провайдера `yandex-cloud/yandex`.
* [`terraform/variables.tf`](terraform/variables.tf) — входные параметры (`cloud_id`, `folder_id`, `prefix`).
* [`terraform/main.tf`](terraform/main.tf) — описание VPC, NAT-шлюза, таблиц маршрутизации, 6 подсетей и 2 групп безопасности.
* [`terraform/outputs.tf`](terraform/outputs.tf) — вывод идентификаторов развёрнутых сетевых ресурсов.

> 📸 *[Скриншот: результат выполнения `terraform apply` и список подсетей/сетей `yc vpc`]*
> <!-- ![Terraform Apply](screenshots/01_terraform_apply.png) -->

> 📸 *[Скриншот: развёрнутые сети и подсети в веб-консоли Yandex Cloud VPC]*
> <!-- ![VPC Console](screenshots/02_vpc_console.png) -->

---

## 4. Очистка ресурсов

После проверки развёрнутой сетевой инфраструктуры и снятия скриншотов все созданные ресурсы были удалены командой `terraform destroy -auto-approve`.
