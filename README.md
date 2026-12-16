# Enterprise Multi-Region YugabyteDB on AWS Infrastructure

A production-grade, enterprise-ready Infrastructure as Code (IaC) repository using **Terraform** to provision a resilient, multi-AZ, distributed **YugabyteDB** cluster on AWS. This architecture leverages a 3-tier Virtual Private Cloud (VPC) spanning multiple Availability Zones with automated placement of T-Server and Master nodes for fault-tolerant Raft consensus, complete with a GitHub Actions CI/CD deployment pipeline.

---

## 🏗️ Architecture Overview

```text
       [ Global Route 53 / Clients ]
                    │
                    ▼
      [ Public Subnets (ALB / App Tier) ]
                    │
                    ▼
     [ Private Subnets (YugabyteDB Nodes) ]
     ├── AZ-a: Master + T-Server (Raft Peer 1)
     ├── AZ-b: Master + T-Server (Raft Peer 2)
     └── AZ-c: Master + T-Server (Raft Peer 3)
```

* **Distributed SQL Topology:** Deploys across 3 Availability Zones with a Replication Factor (RF) of 3, ensuring zero data loss (`RPO = 0`) and automatic failover (`RTO < 5s`).
* **VPC Isolation:** Public, private application, and isolated database subnets with NAT Gateways.
* **Security-First:** Least-privilege security groups restricting inter-node gossip traffic (ports 7000, 7100, 9000, 9100) and client traffic (5433 for YSQL, 9042 for YCQL).

---

## 📁 Repository Directory Structure

```text
yugabyte-aws-enterprise-terraform/
├── .github/
│   └── workflows/
│       └── terraform-ci-cd.yml      # Automated CI/CD pipeline (Plan on PR, Apply on Merge)
├── environments/
│   ├── production/
│   │   ├── backend.tf               # Remote backend (S3 + DynamoDB state locking)
│   │   ├── main.tf                  # Production environment configuration
│   │   └── terraform.tfvars         # Variable values for production
├── modules/
│   ├── alb/                         # Application Load Balancer & Target Groups
│   ├── security_groups/             # Least-privilege ingress/egress firewall rules for Yugabyte
│   ├── vpc/                         # 3-tier VPC (Public, Private, Database subnets + NAT Gateways)
│   └── yugabyte_cluster/            # Multi-AZ EC2 Auto Scaling or distributed instances running YugabyteDB
├── .gitignore
└── README.md
```

---

## ⚙️ Prerequisites

* **Terraform** (v1.8.0 or higher)
* **AWS CLI** (configured with appropriate administrative permissions)
* Remote S3 state backend bucket and DynamoDB table.

---

## 🚀 Getting Started Locally

1. **Clone or unzip the repository:**
   ```bash
   cd environments/production
   ```
2. **Initialize Terraform:**
   ```bash
   terraform init
   ```
3. **Preview changes:**
   ```bash
   terraform plan
   ```
4. **Apply infrastructure:**
   ```bash
   terraform apply
   ```
