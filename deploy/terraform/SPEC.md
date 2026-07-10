# Spec: OpenMed DevSecOps Cloud Infrastructure

## Objective
Provide "1-click" Terraform modules for AWS, GCP, and Azure that deploy the OpenMed product into a highly secure, healthcare-ready Kubernetes environment. Target users are enterprise DevOps teams and hospital IT admins deploying OpenMed into their own cloud environments securely. Success means a customer can apply the Terraform module and receive a fully functional, isolated, compute-optimized, and encrypted-by-default OpenMed API endpoint with WAF protection.

## Tech Stack
- **Infrastructure as Code:** Terraform >= 1.5.0
- **Cloud Providers:** AWS (EKS), GCP (GKE), Azure (AKS)
- **Deployment:** Helm (via Terraform `helm_release` provider)
- **App Stack:** OpenMed Kubernetes Helm Chart (CPU inference optimized)

## Commands
```bash
# Initialize Terraform
terraform init

# Validate configuration and security (using tfsec)
terraform validate
tfsec .

# Plan deployment
terraform plan -out=tfplan

# Apply deployment
terraform apply tfplan
```

## Project Structure
```text
deploy/terraform/
├── aws/                   # EKS cluster, VPC, WAF, Helm release, EBS CSI
├── gcp/                   # GKE private cluster, VPC, Cloud Armor, Helm release, PD CSI
├── azure/                 # AKS private cluster, VNet, App Gateway WAF, Helm release
└── modules/               # Shared Terraform logic if applicable
deploy/helm/openmed-service/ # Updates for NetworkPolicies & HPA
```

## Code Style
Terraform will follow standard `terraform fmt` guidelines. Resources will be tagged comprehensively.
```hcl
resource "aws_eks_cluster" "openmed" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn
  vpc_config {
    subnet_ids              = aws_subnet.private[*].id
    endpoint_private_access = true
    endpoint_public_access  = false # Enforce private endpoint
  }
}
```

## Testing Strategy
- **Static Analysis:** Use `tfsec` in CI to ensure no security misconfigurations.
- **Validation:** `terraform validate` and `terraform fmt -check` must pass.
- **Helm Linting:** `helm lint` on the `openmed-service` chart.

## Boundaries
- **Always:** Enforce private control planes/nodes, enable KMS/CMEK encryption for model cache volumes, implement strict NetworkPolicies, use compute-optimized node pools, configure Cluster Autoscaler & HPA, and bind Workload Identity for least-privilege.
- **Ask first:** Modifying the core OpenMed container image.
- **Never:** Expose Kubernetes nodes to the public internet, use default/open security groups, or hardcode remote backend configurations (provide examples instead).

## Success Criteria
- Terraform modules exist for AWS, GCP, and Azure.
- Modules provision a private, compute-optimized Kubernetes cluster.
- The `openmed-service` Helm chart is successfully deployed via Terraform onto the cluster with HPA enabled.
- Cloud native WAFs protect the ingress endpoints.
- Persistent Volumes (for model cache) are encrypted at rest with Customer-Managed Keys (KMS/CMK).
- Workload Identity is configured for the OpenMed pods.
