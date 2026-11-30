# Домашнее задание №15: Настройка процесса CI/CD для облачного решения (DevSecOps)

**Цель работы:** Спроектировать и реализовать автоматизированный процесс **CI/CD** для облачного приложения в Yandex Cloud с интеграцией проверок безопасности (SAST, сканирование контейнеров, запуск от непривилегированного пользователя, управление секретами и принципом минимальных привилегий) на всех этапах жизненного цикла.

---

## 1. Архитектура CI/CD-пайплайна

```mermaid
flowchart LR
    Dev["Developer<br/>(git push / PR)"] --> GH["GitHub Actions<br/>(.github/workflows/hw15-cicd.yml)"]

    subgraph Stage1 ["1. Build & Test"]
        Lint["Flake8 Linter"] --> Unit["Unit Tests (unittest)"]
    end

    subgraph Stage2 ["2. Security (DevSecOps)"]
        SAST["SAST Scan (Bandit)"] --> Build["Docker Build (Non-Root User)"] --> Trivy["Container Scan (Trivy CVE)"]
    end

    subgraph Stage3 ["3. Continuous Deployment"]
        IAM["Yandex IAM Auth<br/>(GitHub Encrypted Secrets)"] --> Deploy["Deploy to Yandex Cloud<br/>(Cloud Functions / Registry)"] --> Smoke["Smoke Test (HTTP 200)"]
    end

    GH --> Stage1 --> Stage2 --> Stage3
```

---

## 2. Меры безопасности на каждом этапе (DevSecOps)

| Этап жизненного цикла | Реализованная практика безопасности | Инструмент / Механизм |
| :--- | :--- | :--- |
| **Разработка (Code)** | Ограничение прав токена пайплайна (`permissions: contents: read`), контроль качества кода | GitHub Actions Permissions, `flake8` |
| **Тестирование (SAST)** | Статический анализ исходного кода на наличие уязвимостей и утечек секретов перед сборкой | `bandit` |
| **Сборка (Container)** | Минимальный базовый образ `python:3.11-slim`, запуск процесса внутри контейнера от непривилегированного пользователя `appuser` (`USER appuser`) | `Dockerfile` |
| **Проверка артефакта** | Сканирование собранного Docker-образа на известные уязвимости (`CRITICAL` / `HIGH` CVE) | `aquasecurity/trivy-action` |
| **Развёртывание (Deploy)** | Хранение ключа сервисного аккаунта в зашифрованных секретах (`YC_SA_KEY`), удаление временного ключа сразу после деплоя, роль SA с минимальными правами (`serverless.functions.admin`) | GitHub Secrets, Yandex IAM |
| **Эксплуатация (Verify)** | Автоматический `Smoke Test` после выката новой версии | Python / HTTP Health Check |

---

## 3. Структура файлов решения

* [`.github/workflows/hw15-cicd.yml`](../.github/workflows/hw15-cicd.yml) — декларативное описание CI/CD-пайплайна GitHub Actions.
* [`app/main.py`](app/main.py) — исходный код облачного сервиса / бессерверной функции.
* [`app/Dockerfile`](app/Dockerfile) — безопасный Dockerfile с непривилегированным пользователем `appuser`.
* [`tests/test_main.py`](tests/test_main.py) — автоматические модульные тесты.

---

## 4. Проверка работы пайплайна

После отправки изменений в ветку `main` пайплайн автоматически запускается во вкладке **Actions** репозитория GitHub и последовательно проходит все 4 стадии (`Lint & Unit Tests` -> `Security SAST Scan` -> `Build & Trivy Vulnerability Scan` -> `Deploy & Smoke Test`).

> 📸 *[Скриншот: успешное выполнение всех 4 стадий пайплайна во вкладке GitHub Actions]*
> <!-- ![GitHub Actions Pipeline](screenshots/01_github_actions.png) -->
