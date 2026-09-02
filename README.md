# EKS_Micro — AWS EKS Infrastructure via Terraform

A modular Terraform configuration that provisions a working Amazon EKS environment on AWS — VPC, remote state storage, EKS control plane, and an auto-scaling managed node group — using a reusable `modules/` + `environments/<env>` layout.

> **Status: Infrastructure foundation complete, workloads in progress.** `terraform apply` in `environments/dev` currently provisions a real VPC, S3 bucket, and EKS cluster with a managed node group. Microservice deployment, autoscaling policies at the pod level, observability, and CI/CD are the next milestones (see Roadmap).

---

## What's Actually Deployed

- **VPC** (`terraform-aws-modules/vpc/aws`): 1 VPC across 2 AZs (`us-west-1a`, `us-west-1c`), 2 public + 2 private subnets, single NAT gateway, DNS hostnames/support enabled, subnets auto-tagged for ELB/internal-ELB discovery (`kubernetes.io/role/elb`, `kubernetes.io/role/internal-elb`).
- **S3 bucket** (`terraform-aws-modules/s3-bucket/aws`): versioned, `BucketOwnerEnforced` ownership — backing Terraform remote state.
- **EKS cluster** (custom `modules/eks`): `dev-eks-cluster` running Kubernetes 1.31, deployed into the VPC's private subnets, with both public and private API endpoint access enabled. Cluster access uses the current EKS **access-entry / API authentication mode** (`bootstrap_cluster_creator_admin_permissions`) rather than the legacy `aws-auth` ConfigMap pattern.
- **Managed node group**: `general-purpose`, `t3.medium`, on-demand capacity, autoscaling between 1–3 nodes (desired 2).
- **IAM**: dedicated cluster role (`AmazonEKSClusterPolicy`) and node role (`AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly`), scoped per-resource rather than reused/broad roles.
- **Remote state**: S3 backend with native S3 state locking (`use_lockfile`), no DynamoDB lock table required.

---

## Repository Structure

```
EKS_Micro/
├── backend/                  # Remote state backend config (S3)
│   ├── main.tf
│   └── variables.tf
├── modules/
│   ├── vpc/                   # Wraps terraform-aws-modules/vpc/aws
│   ├── s3/                    # Wraps terraform-aws-modules/s3-bucket/aws
│   ├── eks/                   # Custom: EKS cluster + node group + IAM roles
│   └── iam/                   # Standalone IAM module (not currently wired in — see note below)
├── environments/
│   └── dev/
│       ├── main.tf            # Wires vpc, s3, and eks modules together
│       ├── variables.tf
│       ├── terraform.tfvars   # Actual dev values (CIDR ranges, instance types, sizing)
│       ├── providers.tf       # AWS provider, region us-west-1
│       └── outputs.tf
└── README.md
```

---

## Architecture

```
                         AWS (us-west-1)
   ┌───────────────────────────────────────────────────────┐
   │                        VPC (10.0.0.0/16)                │
   │                                                          │
   │   AZ: us-west-1a                 AZ: us-west-1c          │
   │  ┌────────────────┐            ┌────────────────┐       │
   │  │ Public Subnet   │            │ Public Subnet   │       │
   │  │ 10.0.1.0/24     │            │ 10.0.2.0/24     │       │
   │  │  (NAT Gateway)  │            │                 │       │
   │  └────────────────┘            └────────────────┘       │
   │  ┌────────────────┐            ┌────────────────┐       │
   │  │ Private Subnet  │            │ Private Subnet  │       │
   │  │ 10.0.3.0/24     │            │ 10.0.4.0/24     │       │
   │  │                 │            │                 │       │
   │  │  ┌───────────────────────────────────┐          │       │
   │  │  │   EKS Managed Node Group           │          │       │
   │  │  │   general-purpose · t3.medium      │          │       │
   │  │  │   ON_DEMAND · min 1 / max 3 / des 2│          │       │
   │  │  └───────────────────────────────────┘          │       │
   │  └────────────────┘            └────────────────┘       │
   │                                                          │
   │            EKS Control Plane — dev-eks-cluster           │
   │            Kubernetes 1.31 · API auth mode                │
   └───────────────────────────────────────────────────────┘

   Terraform state → S3 bucket (versioned, BucketOwnerEnforced) + native S3 lock
```

---

## Getting Started

```bash
git clone https://github.com/appoc0014/EKS_Micro.git
cd EKS_Micro/environments/dev

terraform init
terraform plan
terraform apply
```

> Requires: Terraform ~> AWS provider 6.0, AWS CLI credentials with permissions to create VPC/EKS/IAM/S3 resources.

**Note:** `terraform init` will currently fail against the `backend/` config as-written — the backend block references `var.bucket_name`/`var.region`, which Terraform backend blocks can't resolve. Until that's fixed, either hardcode the bucket/region in `backend/main.tf` or supply them via `terraform init -backend-config="bucket=<name>" -backend-config="region=<region>"`.

After apply, connect `kubectl`:

```bash
aws eks update-kubeconfig --name dev-eks-cluster --region us-west-1
```

---

## Technologies Used

| Tool | Purpose |
|---|---|
| Terraform (AWS provider ~> 6.0) | Infrastructure as Code |
| `terraform-aws-modules/vpc/aws` | VPC, subnets, NAT, routing |
| `terraform-aws-modules/s3-bucket/aws` | S3 bucket for remote state |
| Amazon EKS (custom module) | Managed Kubernetes control plane, API auth mode |
| EKS Managed Node Group | Auto-scaling EC2 worker capacity |
| AWS IAM | Least-privilege cluster and node roles |
| S3 native locking | Terraform state storage + locking (no DynamoDB) |

---

## Cost Awareness

Every setting in `terraform.tfvars` is chosen to keep this cheap to run as a demo environment: single NAT gateway (not one per AZ), `t3.medium` on-demand nodes, small 1–3 node autoscaling range. Still provisions billable resources (EKS control plane hourly cost, EC2, NAT Gateway) — run `terraform destroy` when not actively demoing.

---

## Roadmap

- [x] VPC, S3 remote state, EKS cluster, managed node group provisioned via `terraform apply`
- [ ] Fix backend variable interpolation (`backend/main.tf`)
- [ ] Wire up or remove unused `modules/iam`
- [ ] Deploy first containerized microservice + pod-level autoscaling (HPA)
- [ ] Add observability (Prometheus/Grafana or CloudWatch Container Insights)
- [ ] EKS add-ons (CoreDNS, kube-proxy, VPC CNI managed add-on versions)
- [ ] GitHub Actions CI/CD for `plan`/`apply`
- [ ] Document teardown / cost controls in more detail

---

## Related Projects

- [`k3s home lab`](#) — self-hosted Kubernetes cluster using FluxCD, Helm, and GitOps workflows; this project extends that experience onto native AWS infrastructure.
