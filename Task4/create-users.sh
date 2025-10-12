#!/bin/bash

# Скрипт создания пользователей для PropDevelopment
echo "Creating users for PropDevelopment RBAC..."

# Функция для создания пользователя
create_user() {
    local username=$1
    local group=$2

    echo "Creating user: $username"

    # Создаем приватный ключ
    openssl genrsa -out ${username}.key 2048

    # Создаем запрос на сертификат
    openssl req -new -key ${username}.key \
        -out ${username}.csr \
        -subj "/CN=${username}/O=${group}"

    # Подписываем сертификат используя CA кластера
    openssl x509 -req -in ${username}.csr \
        -CA ~/.minikube/ca.crt \
        -CAkey ~/.minikube/ca.key \
        -CAcreateserial \
        -out ${username}.crt \
        -days 365

    # Добавляем пользователя в kubeconfig
    kubectl config set-credentials ${username} \
        --client-certificate=${username}.crt \
        --client-key=${username}.key

    # Создаем контекст для пользователя
    kubectl config set-context ${username}-context \
        --cluster=minikube \
        --user=${username} \
        --namespace=default

    echo "User $username created successfully"
    echo "---"
}

# Создаем пользователей для разных ролей
create_user "devops-admin" "devops"
create_user "developer-john" "developers"
create_user "security-analyst" "security"
create_user "smart-home-operator" "operators"

echo "All users created successfully!"
