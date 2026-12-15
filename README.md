# DevOps Portfolio: Notes API

Dự án DevOps end-to-end, **chi phí 0 USD**: một REST API nhỏ được kiểm thử, quét bảo mật, đóng gói Docker, triển khai lên Kubernetes theo mô hình GitOps, giám sát bằng Prometheus/Grafana, cùng một phần serverless trên AWS dựng bằng Terraform.

## Kiến trúc

```
 git push ──► GitHub Actions ──────────────────────────────────────────┐
              │ 1. ruff + pytest                                         │
              │ 2. docker build (multi-stage, non-root)                  │
              │ 3. Trivy scan ──► tab Security (SARIF), chặn nếu CRITICAL│
              │ 4. push image ──► GHCR (ghcr.io/<user>/notes-api)        │
              │ 5. commit tag mới vào k8s/overlays/dev                   │
              ▼                                                          │
         Git repo (nguồn sự thật) ◄──── ArgoCD theo dõi & tự sync ──┐    │
                                                                    │    │
   ┌──────────── kind cluster trên máy bạn ────────────────────────┴─┐  │
   │  namespace notes:      notes-api (2 replicas, probes, limits)   │  │
   │  namespace argocd:     ArgoCD                                   │  │
   │  namespace monitoring: Prometheus ──scrape /metrics──► Grafana  │  │
   └──────────────────────────────────────────────────────────────────┘  │
                                                                         │
   AWS (Terraform): Lambda Function URL ─► DynamoDB   + AWS Budget $1 alert
```

## Cấu trúc thư mục

| Thư mục | Nội dung |
|---|---|
| `app/` | FastAPI app, test, endpoint `/metrics` |
| `Dockerfile` | Build multi-stage, chạy user không phải root |
| `.github/workflows/` | CI/CD và kiểm tra Terraform |
| `k8s/` | Manifest Kubernetes (Kustomize: base + overlay dev) |
| `argocd/` | ArgoCD Application (GitOps) |
| `monitoring/` | Cấu hình Prometheus + Grafana |
| `terraform/` | Lambda, DynamoDB, IAM least-privilege, Budget |
| `scripts/` | Script dựng môi trường local |

## Vì sao miễn phí 100%

| Thành phần | Lý do không tốn tiền |
|---|---|
| GitHub Actions, GHCR | Miễn phí cho repo và package **public** |
| kind, ArgoCD, Prometheus, Grafana | Mã nguồn mở, chạy trên máy bạn |
| AWS Lambda | Always Free: 1 triệu request/tháng |
| DynamoDB | Always Free: 25 GB, 25 RCU/WCU (bảng dùng 1/1) |
| Lambda Function URL | Không tính phí riêng (thay cho API Gateway) |
| CloudWatch Logs | Log giữ 1 ngày, nằm trong hạn mức free |
| AWS Budgets | Budget cảnh báo thường không tính phí |

Tài khoản AWS tạo từ 15/07/2025 được chọn **Free plan**: không bị tính tiền cho đến khi bạn tự nâng cấp lên Paid plan. Hãy giữ Free plan. Sau khi demo xong, chạy `terraform destroy` cho chắc.

---

## Hướng dẫn từng bước

### Bước 0. Cài công cụ (một lần)

- Docker Desktop (Windows/macOS) hoặc Docker Engine (Linux). Máy nên có từ 8 GB RAM.
- [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation), [kubectl](https://kubernetes.io/docs/tasks/tools/), [helm](https://helm.sh/docs/intro/install/)
- [Terraform](https://developer.hashicorp.com/terraform/install), [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- Git và Python 3.12
- Windows: nên chạy mọi lệnh trong **WSL2 (Ubuntu)**.

### Bước 1. Chạy app trên máy

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r app/requirements-dev.txt
pytest -q app                      # 3 test phải pass
uvicorn app.main:app --reload      # mở http://localhost:8000/docs
docker build -t notes-api:local . && docker run -p 8000:8000 notes-api:local
```

### Bước 2. Đưa lên GitHub

1. Tạo repo **public** tên `devops-portfolio` trên GitHub (không tick README).
2. Thay chữ OWNER trong manifest bằng tên GitHub của bạn:
   ```bash
   ./scripts/set-owner.sh <ten-github>
   ```
3. Repo > Settings > Actions > General > Workflow permissions: chọn **Read and write permissions** (để bước GitOps commit được).
4. Đẩy code:
   ```bash
   git init -b main && git add . && git commit -m "Initial commit"
   git remote add origin https://github.com/<ten-github>/devops-portfolio.git
   git push -u origin main
   ```
5. Vào tab **Actions** xem pipeline chạy. Khi xong, vào trang cá nhân GitHub > **Packages** > `notes-api` > Package settings > **Change visibility > Public** (để cluster kéo image không cần mật khẩu).

### Bước 3. Kubernetes + ArgoCD + Monitoring trên máy

```bash
./scripts/bootstrap-local.sh
```

Script tạo cluster kind, cài Prometheus/Grafana, cài ArgoCD và tạo Application. Cuối script in ra lệnh port-forward để mở ArgoCD, Grafana và app.

Thử GitOps: sửa `app/main.py` (ví dụ thêm một endpoint), commit và push. Pipeline build image mới, commit tag mới vào `k8s/overlays/dev`, ArgoCD tự cập nhật cluster trong khoảng 3 phút.

Trong Grafana, vào Explore và chạy query `rate(http_requests_total{namespace="notes"}[1m])` để xem lưu lượng. Bạn có thể lưu thành dashboard và chụp màn hình cho README.

### Bước 4. Phần AWS bằng Terraform

1. Tạo tài khoản AWS, chọn **Free plan**. Bật MFA cho root.
2. Vào IAM tạo user riêng cho Terraform (đừng dùng root), tạo access key, rồi `aws configure` (region `ap-southeast-1`).
3. Chạy:
   ```bash
   cd terraform
   cp terraform.tfvars.example terraform.tfvars   # sửa email của bạn
   terraform init
   terraform plan
   terraform apply
   ```
4. Xác nhận email từ AWS Budgets nếu có. Mở `function_url` ở output: mỗi lần tải lại, số `visits` tăng lên.
5. Xong demo: `terraform destroy`.

### Bước 5. Làm đẹp repo

- Chụp ảnh: pipeline xanh, ArgoCD "Synced/Healthy", dashboard Grafana, kết quả Trivy ở tab Security. Thêm vào README.
- Thêm badge CI: `![CI](https://github.com/<ten-github>/devops-portfolio/actions/workflows/ci-cd.yaml/badge.svg)`

## Dọn dẹp

```bash
kind delete cluster --name devops-portfolio
cd terraform && terraform destroy
```
