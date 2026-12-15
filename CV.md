# Gợi ý ghi CV

**Tên dự án:** End-to-end DevOps Pipeline on Kubernetes & AWS Serverless · github.com/<ten-github>/devops-portfolio

**Tiếng Anh (khuyên dùng cho CV DevOps/Cloud):**

- Built a CI/CD pipeline with GitHub Actions that lints, tests, builds a multi-stage Docker image, scans it with Trivy (blocking CRITICAL CVEs, SARIF results in GitHub Security) and publishes to GitHub Container Registry.
- Implemented GitOps with ArgoCD and Kustomize: the pipeline commits each new image tag to Git and ArgoCD auto-syncs the Kubernetes cluster with self-healing and pruning.
- Deployed the service on Kubernetes (kind) with readiness/liveness probes, resource limits, non-root and read-only containers.
- Set up observability with Prometheus and Grafana (kube-prometheus-stack), collecting app metrics via ServiceMonitor.
- Provisioned AWS serverless infrastructure (Lambda Function URL, DynamoDB, IAM least privilege, CloudWatch Logs) with Terraform, validated in CI with `terraform fmt` and `validate`.
- Kept cloud cost at $0 using AWS Free Tier and an AWS Budgets alert; hardened the supply chain by pinning GitHub Actions to commit SHAs.

**Tech:** Docker, Kubernetes, Kustomize, ArgoCD, GitHub Actions, Trivy, Prometheus, Grafana, Terraform, AWS (Lambda, DynamoDB, IAM, CloudWatch, Budgets), Python/FastAPI

**Tiếng Việt (nếu CV tiếng Việt):**

- Xây dựng pipeline CI/CD bằng GitHub Actions: kiểm thử, build Docker image, quét lỗ hổng bằng Trivy và đẩy image lên GHCR.
- Triển khai GitOps với ArgoCD: pipeline cập nhật tag image trong Git, ArgoCD tự đồng bộ lên Kubernetes.
- Giám sát ứng dụng bằng Prometheus và Grafana.
- Dựng hạ tầng serverless trên AWS (Lambda, DynamoDB, IAM) bằng Terraform, chi phí 0 USD nhờ Free Tier và cảnh báo AWS Budgets.

**Mẹo phỏng vấn:** chuẩn bị giải thích được vì sao chọn GitOps thay vì `kubectl apply` trong CI, vì sao pin action theo SHA, và cách bạn chắc chắn không tốn tiền AWS.
