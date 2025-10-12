#!/bin/bash

echo "Привязываю роли к пользователям для PropDevelopment..."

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

cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: developer-binding
  namespace: smart-home
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: namespace-admin
subjects:
- kind: User
  name: developer
  apiGroup: rbac.authorization.k8s.io
EOF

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

echo "Все роли успешно созданы!"

echo ""
echo "Проверяю настройки RBAC:"
echo "====================="
kubectl get clusterroles | grep -E "(cluster-configurator|view-only)"
kubectl get roles -n smart-home
kubectl get clusterrolebindings | grep -E "(devops-admin|security-analyst)"
kubectl get rolebindings -n smart-home
