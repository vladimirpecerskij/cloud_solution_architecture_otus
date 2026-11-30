# Домашнее задание №14: Развёртывание спроектированной пользовательской иерархии и ролевой модели (IAM / RBAC)

**Цель работы:** Спроектировать переиспользуемый шаблон пользовательской иерархии и ролевой модели доступа (RBAC) для облачных проектов на основе принципа минимальных привилегий (*Least Privilege*) и развернуть её в Yandex Cloud с помощью **Terraform**.

---

## 1. Архитектура ролевой модели (RBAC)

```mermaid
flowchart LR
    Folder["Yandex Cloud Folder<br/>(Project Scope)"]

    subgraph Roles ["Субъекты ролевой модели (otus-rbac-*)"]
        Admin["otus-rbac-platform-admin<br/>(Администратор платформы)"]
        Sec["otus-rbac-security-auditor<br/>(Инженер ИБ / Аудитор)"]
        CICD["otus-rbac-cicd-deployer<br/>(Пайплайны CI/CD)"]
        Dev["otus-rbac-developer<br/>(Разработчик)"]
        K8s["otus-rbac-workload-k8s<br/>(Кластер и ноды K8s)"]
    end

    Admin -->|"admin"| Folder
    Sec -->|"viewer, audit-trails.viewer, logging.reader"| Folder
    CICD -->|"container-registry.images.pusher,<br/>compute.operator, serverless.functions.admin"| Folder
    Dev -->|"viewer, k8s.tunnelClusters.agent"| Folder
    K8s -->|"k8s.clusters.agent, vpc.publicAdmin,<br/>container-registry.images.puller"| Folder
```

---

## 2. Матрица ролей и полномочий

| Субъект (`Service Account`) | Назначенные IAM-роли | Зона ответственности и обоснование (Least Privilege) |
| :--- | :--- | :--- |
| **`otus-rbac-platform-admin`** | `admin` | Полное управление ресурсами проекта без права изменения биллинга облака |
| **`otus-rbac-security-auditor`** | `viewer`, `audit-trails.viewer`, `logging.reader` | Аудит конфигураций, логов и событий безопасности в режиме *Read-Only* |
| **`otus-rbac-cicd-deployer`** | `container-registry.images.pusher`, `compute.operator`, `serverless.functions.admin` | Публикация Docker-образов и развёртывание приложений без доступа к IAM и сетям |
| **`otus-rbac-developer`** | `viewer`, `k8s.tunnelClusters.agent` | Просмотр ресурсов и отладка подов в кластере без ручного изменения инфраструктуры |
| **`otus-rbac-workload-k8s`** | `k8s.clusters.agent`, `vpc.publicAdmin`, `container-registry.images.puller` | Системная учётная запись для работы узлов Kubernetes и скачивания образов |

---

## 3. Структура Terraform-шаблона (`terraform/`)

* [`terraform/versions.tf`](terraform/versions.tf) — настройка провайдера `yandex-cloud/yandex`.
* [`terraform/variables.tf`](terraform/variables.tf) — декларативная матрица ролей `role_matrix`.
* [`terraform/main.tf`](terraform/main.tf) — создание субъектов (`yandex_iam_service_account`), назначение IAM-привязок и выпуск ключа для CI/CD.
* [`terraform/outputs.tf`](terraform/outputs.tf) — вывод идентификаторов субъектов и назначенных прав.

> 📸 *[Скриншот: результат выполнения `terraform apply` и таблица прав доступа `yc resource-manager folder list-access-bindings`]*
> <!-- ![Terraform IAM Apply](screenshots/01_terraform_iam_apply.png) -->

> 📸 *[Скриншот: развёрнутые субъекты ролевой модели в разделе IAM веб-консоли Yandex Cloud]*
> <!-- ![IAM Console](screenshots/02_iam_console.png) -->

---

## 4. Очистка ресурсов

После проверки развёрнутой ролевой модели и снятия скриншотов все тестовые сервисные аккаунты, ключи и IAM-привязки были удалены командой `terraform destroy -auto-approve`.
