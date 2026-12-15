#!/usr/bin/env bash
# Dựng toàn bộ môi trường local: kind cluster + monitoring + ArgoCD + app
set -euo pipefail

echo "==> 1/4 Tạo Kubernetes cluster bằng kind"
kind get clusters | grep -q '^devops-portfolio$' || kind create cluster --config kind-config.yaml

echo "==> 2/4 Cài Prometheus + Grafana (kube-prometheus-stack)"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null
helm repo update >/dev/null
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace -f monitoring/values.yaml --wait --timeout 10m

echo "==> 3/4 Cài ArgoCD"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl -n argocd rollout status deploy/argocd-server --timeout=5m

echo "==> 4/4 Tạo ArgoCD Application cho notes-api"
kubectl apply -f argocd/application.yaml

cat <<MSG

Xong! Các lệnh hữu ích:
  Mật khẩu ArgoCD (user admin):
    kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
  Mở ArgoCD:   kubectl -n argocd port-forward svc/argocd-server 8080:443      -> https://localhost:8080
  Mở Grafana:  kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80 -> http://localhost:3000 (admin/admin)
  Gọi app:     kubectl -n notes port-forward svc/notes-api 8000:80           -> http://localhost:8000/docs
  Xoá hết:     kind delete cluster --name devops-portfolio
MSG
