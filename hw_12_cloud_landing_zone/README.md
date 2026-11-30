# Домашнее задание №12: Проектирование и развёртывание Cloud Landing Zone (Terraform)

**Цель работы:** Спроектировать переиспользуемый эталонный шаблон **Cloud Landing Zone (CLZ)** для Yandex Cloud с разделением сред, ролевой моделью доступа (IAM/RBAC), мультизональной сетевой инфраструктурой и централизованным аудитом безопасности в виде кода **Terraform**.

---

## 1. Верхнеуровневая диаграмма Cloud Landing Zone

```mermaid
flowchart TB
    Org["Yandex Cloud Organization / Billing Account"] --> Cloud["Cloud: Platform & Workloads"]

    Cloud --> Shared["Folder: otus-clz-shared<br/>(Shared Services & Security)"]
    Cloud --> Stage["Folder: otus-clz-stage<br/>(Pre-Production / Testing)"]
    Cloud --> Prod["Folder: otus-clz-prod<br/>(Production Workloads)"]

    subgraph Shared_Box ["Shared Services (10.10.0.0/16)"]
        CR["Container Registry (otus-clz-registry)"]
        AT["Audit Trails + Object Storage"]
        TF["Object Storage (Terraform State)"]
        SA_CICD["SA: cicd-sa (images.pusher)"]
        SA_SEC["SA: audit-sa (audit-trails.viewer)"]
    end

    subgraph Stage_Box ["Stage Environment (10.20.0.0/16)"]
        VPC_S["VPC: otus-clz-stage-vpc<br/>Subnets: AZ-A (10.20.1.0/24), AZ-D (10.20.2.0/24)<br/>+ NAT Gateway + Security Group"]
        SA_KS["SA: k8s-stage-sa (k8s.clusters.agent, images.puller)"]
    end

    subgraph Prod_Box ["Prod Environment (10.30.0.0/16)"]
        VPC_P["VPC: otus-clz-prod-vpc<br/>Subnets: AZ-A (10.30.1.0/24), AZ-D (10.30.2.0/24)<br/>+ NAT Gateway + Security Group"]
        SA_KP["SA: k8s-prod-sa (k8s.clusters.agent, images.puller)"]
    end

    Shared --- Shared_Box
    Stage --- Stage_Box
    Prod --- Prod_Box

    SA_CICD -. "Deploy (editor)" .-> Stage
    SA_CICD -. "Deploy (editor)" .-> Prod
    SA_KS -. "Pull images" .-> CR
    SA_KP -. "Pull images" .-> CR
    AT -. "Collects all management events" .-> Cloud
```

---

## 2. Описание проектных решений

### Шаг 1. Структура облаков и директорий
* **`otus-clz-shared`** — общие сервисы: `Container Registry`, бакет `Terraform State` с версионированием, сервисные аккаунты CI/CD и централизованный аудит `Audit Trails`.
* **`otus-clz-stage`** — среда предпромышленного тестирования.
* **`otus-clz-prod`** — изолированный продуктивный контур с отдельными сетевыми границами и правами доступа.

### Шаг 2 и 3. Ролевая модель, пользователи и политики IAM

| Субъект / Группа | Область действия | Назначенные роли | Назначение |
| :--- | :--- | :--- | :--- |
| **Platform / Security Admins** | `Cloud` | `admin`, `audit-trails.admin` | Управление структурой облака, сетями и политиками безопасности |
| **Developers** | `Folder: stage` | `editor` | Разработка в Stage (в `prod` доступ только на чтение `viewer`) |
| **`otus-clz-cicd-sa`** | `shared`, `stage`, `prod` | `container-registry.images.pusher`, `editor` | Сборка образов и деплой релизов через CI/CD |
| **`otus-clz-k8s-stage-sa` / `prod-sa`** | `stage` / `prod` и `shared` | `k8s.clusters.agent`, `container-registry.images.puller` | Работа узлов Kubernetes и загрузка образов из общего реестра |
| **`otus-clz-audit-sa`** | `Cloud` и `shared` | `audit-trails.viewer`, `storage.uploader` | Запись аудит-логов всего облака в бакет безопасности |

### Шаг 4. Сетевая инфраструктура (Multi-AZ VPC)

| Среда | Имя VPC | Подсеть `ru-central1-a` | Подсеть `ru-central1-d` | Выход в интернет | Security Group |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Shared** | `otus-clz-shared-vpc` | `10.10.1.0/24` | `10.10.2.0/24` | NAT Gateway (`0.0.0.0/0`) | TCP `443`, TCP `80`, Internal `ANY` |
| **Stage** | `otus-clz-stage-vpc` | `10.20.1.0/24` | `10.20.2.0/24` | NAT Gateway (`0.0.0.0/0`) | TCP `443`, TCP `80`, Internal `ANY` |
| **Prod** | `otus-clz-prod-vpc` | `10.30.1.0/24` | `10.30.2.0/24` | NAT Gateway (`0.0.0.0/0`) | TCP `443`, TCP `80`, Internal `ANY` |

---

## 3. Заготовки Terraform-скриптов (`terraform/`)
* [`terraform/versions.tf`](terraform/versions.tf) — настройка Terraform и провайдера `yandex-cloud/yandex`.
* [`terraform/variables.tf`](terraform/variables.tf) — параметризация проекта (`project_prefix`, `environments`, CIDR-блоки).
* [`terraform/organization.tf`](terraform/organization.tf) — каталоги сред, `Container Registry` и бакет под `Terraform State`.
* [`terraform/iam.tf`](terraform/iam.tf) — сервисные аккаунты и IAM-политики.
* [`terraform/network.tf`](terraform/network.tf) — сети VPC, NAT-шлюзы, таблицы маршрутизации и подсети Multi-AZ.
* [`terraform/security.tf`](terraform/security.tf) — группы безопасности (`Security Groups`) и аудит `Audit Trails`.
* [`terraform/outputs.tf`](terraform/outputs.tf) — выходные значения идентификаторов созданных ресурсов.
* [`terraform/terraform.tfvars.example`](terraform/terraform.tfvars.example) — шаблон переменных для быстрого старта в новом проекте.
