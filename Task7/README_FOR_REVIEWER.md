# README: Задание 7 - аудит и обеспечение соответствия политике безопасности контейнеров

Здравствуйте!

Этот документ содержит инструкции и пояснения для проверки Задания 7. В рамках этой задачи была реализована двухуровневая система обеспечения безопасности для подов в кластере Kubernetes с использованием Pod Security Admission (PSA) и OPA Gatekeeper.

## Цель задания

Основная цель — выявить и заблокировать развертывание подов, которые нарушают установленные требования безопасности, а также настроить политику аудита для отслеживания таких событий.

## Структура файлов

```Text
Task7/
├── 01-create-namespace.yaml        # Создание namespace 'audit-zone' с политикой PSA 'restricted'
├── insecure-manifests/             # Манифесты с НАРУШЕНИЯМИ политик безопасности
│   ├── 01-privileged-pod.yaml
│   ├── 02-hostpath-pod.yaml
│   └── 03-root-user-pod.yaml
├── secure-manifests/               # ИСПРАВЛЕННЫЕ манифесты, соответствующие политикам
│   ├── 01-secure.yaml
│   ├── 02-secure.yaml
│   └── 03-secure.yaml
├── gatekeeper/                     # Конфигурация для OPA Gatekeeper
│   ├── constraint-templates/       # Шаблоны правил (логика на Rego)
│   │   ├── privileged.yaml
│   │   ├── hostpath.yaml
│   │   └── runasnonroot.yaml
│   └── constraints/                # Применение правил к namespace 'audit-zone'
│       ├── privileged.yaml
│       ├── hostpath.yaml
│       └── runasnonroot.yaml
├── verify/                         # Скрипты для автоматической проверки
│   ├── verify-admission.sh
│   └── validate-security.sh
├── audit-policy.yaml               # Политика аудита для API-сервера
└── README_FOR_REVIEWER.md          # Этот файл
```

## Как проверить решение

### Шаг 0: предварительные требования

1. У вас должен быть доступ к кластеру Kubernetes через `kubectl`.

2. В кластере должен быть установлен OPA Gatekeeper. Если он не установлен, вы можете сделать это с помощью команды:

    ```sh
    kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.11/deploy/gatekeeper.yaml
    ```

    (Пожалуйста, подождите пару минут, пока все поды Gatekeeper запустятся).

### Шаг 1: настройка среды

Примените все необходимые конфигурации: пространство имен и политики Gatekeeper.

```Bash
# 1. Создаем namespace с политикой Pod Security Admission
kubectl apply -f 01-create-namespace.yaml

# 2. Применяем шаблоны правил для Gatekeeper
kubectl apply -f gatekeeper/constraint-templates/

# 3. Применяем сами правила
kubectl apply -f gatekeeper/constraints/
```

### Шаг 2: запуск верификационных скриптов

Скрипты находятся в директории `verify/`. Пожалуйста, запускайте их из корневой директории `Task7/`.

1. Проверка блокировки небезопасных подов:
    Этот скрипт пытается создать поды с нарушениями. Ожидаемый результат — успех, который означает, что все попытки создания были **правильно заблокированы.

    ```Bash
    bash ./verify/verify-admission.sh
    ```

    Вы должны увидеть `SUCCESS` для каждого манифеста и итоговое сообщение `Verification successful!`.

2. Проверка развертывания безопасных подов:
    Этот скрипт создает поды, которые соответствуют всем политикам. Ожидаемый результат — успешное применение всех манифестов.

    ```Bash
    bash ./verify/validate-security.sh
    ```

    Вы должны увидеть `SUCCESS` для каждого манифеста и итоговое сообщение `Validation successful!`. Скрипт автоматически удалит созданные ресурсы после проверки.

### Шаг 3: Очистка ресурсов

После проверки, пожалуйста, выполните следующие команды для удаления всех созданных ресурсов:

```sh
kubectl delete -f gatekeeper/constraints/
kubectl delete -f gatekeeper/constraint-templates/
kubectl delete -f 01-create-namespace.yaml
```

## Пояснения к компонентам

* Pod Security Admission (PSA): файл `01-create-namespace.yaml` с помощью метки `pod-security.kubernetes.io/enforce: restricted` активирует встроенный в Kubernetes механизм контроля безопасности. Это наш первый, базовый уровень защиты.

* OPA Gatekeeper: конфигурации в директории `gatekeeper/` обеспечивают более гранулярный и настраиваемый контроль.

  * `constraint-templates/` определяют логику правил (например, "искать `privileged: true` в спецификации контейнера").

  * `constraints/` активируют эти правила для пространства имен `audit-zone`.

* Audit Policy (`audit-policy.yaml`): этот файл предназначен для конфигурации API-сервера Kubernetes. Он настроен так, чтобы записывать в журнал аудита все попытки создания/изменения подов в `audit-zone` с полным телом запроса и ответа. Это позволяет постфактум анализировать, какие небезопасные конфигурации пытались применить и почему они были отклонены.

Спасибо за проверку!
