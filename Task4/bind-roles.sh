#!/bin/bash

echo "Binding roles to users for PropDevelopment..."

# 1. Привязываем cluster-admin к devops-admin
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: devops-admin-binding
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
- kind: User
  name: devops-admin
  apiGroup: rbac.authorization.k8s.io
EOF

# 2. Привязываем namespace-admin к developer в namespace smart-home
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: developer-john-binding
  namespace: smart-home
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: namespace-admin
subjects:
- kind: User
  name: developer-john
  apiGroup: rbac.authorization.k8s.io
EOF

# 3. Привязываем view-only к security-analyst (на уровне кластера)
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: security-analyst-binding
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: view-only
subjects:
- kind: User
  name: security-analyst
  apiGroup: rbac.authorization.k8s.io
EOF

# 4. Привязываем secret-reader к smart-home-operator в namespace smart-home
cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: smart-home-operator-binding
  namespace: smart-home
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: secret-reader
subjects:
- kind: User
  name: smart-home-operator
  apiGroup: rbac.authorization.k8s.io
EOF

# 5. Создаем ServiceAccount для интеграции с партнерской системой "Умный дом"
kubectl create serviceaccount smart-home-service -n smart-home --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: smart-home-service-binding
  namespace: smart-home
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: secret-reader
subjects:
- kind: ServiceAccount
  name: smart-home-service
  namespace: smart-home
EOF

echo "All role bindings created successfully!"

# Проверка созданных привязок
echo ""
echo "Verifying RBAC setup:"
echo "====================="
kubectl get clusterroles | grep -E "(cluster-configurator|view-only)"
kubectl get roles -n smart-home
kubectl get clusterrolebindings | grep -E "(devops-admin|security-analyst)"
kubectl get rolebindings -n smart-home
