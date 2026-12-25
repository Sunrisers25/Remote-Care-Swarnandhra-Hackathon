# RemoteCare Cloud Deployment Architecture

## 1. Overview
RemoteCare is architected as a HIPAA-compliant, highly available, multi-tenant cloud application. This document details the production deployment architecture on Amazon Web Services (AWS) using containerized microservices, managed data stores, and event-driven worker queues.

```
                     +---------------------------------------+
                     |            Route 53 DNS               |
                     +---------------------------------------+
                                         |
                                         v
                     +---------------------------------------+
                     |         AWS WAF & CloudFront          |
                     +---------------------------------------+
                                         |
                                         v
                     +---------------------------------------+
                     |     Application Load Balancer (ALB)   |
                     |          (TLS 1.3 Termination)        |
                     +---------------------------------------+
                                         |
            +----------------------------+----------------------------+
            |                                                         |
            v                                                         v
+------------------------+                               +------------------------+
|  ECS Fargate Service   |                               |  ECS Fargate Service   |
|     (API Server)       |<----------------------------->|   (Background Worker)  |
|  Auto-scaled: 2-20     |         Redis Cluster         |  Auto-scaled on SQS    |
+------------------------+      (ElastiCache Redis)      +------------------------+
            |                   - Idempotency Cache                   ^
            |                   - Rate Limiter Token Bucket           |
            |                   - Circuit Breaker Metrics             |
            v                                                         |
+------------------------+                               +------------------------+
|  Aurora PostgreSQL     |                               |      Amazon SQS        |
|  (Multi-AZ Cluster)    |                               |    - Ingestion Queue   |
|  - Tenant Isolation    |                               |    - Dead-Letter Queue |
|  - Encrypted at Rest   |                               +------------------------+
+------------------------+
```

---

## 2. Infrastructure Components

### 2.1 Networking & VPC
- **VPC Configuration**: Dedicated 3-Tier VPC across 3 Availability Zones (`us-east-1a`, `us-east-1b`, `us-east-1c`).
  - **Public Subnets**: Application Load Balancers and NAT Gateways.
  - **Private Application Subnets**: ECS Fargate Tasks (API and Worker instances) with zero direct internet inbound access.
  - **Private Isolated Data Subnets**: RDS Aurora PostgreSQL and ElastiCache Redis; no internet access or NAT route.
- **Security Groups**: Principle of least privilege.
  - ALB SG: Ingress 443 from CloudFront/WAF; egress to ECS SG on port 3000.
  - ECS SG: Ingress 3000 from ALB SG; egress to RDS SG (5432) and Redis SG (6379).
  - RDS SG: Ingress 5432 exclusively from ECS SG.
  - Redis SG: Ingress 6379 exclusively from ECS SG.

### 2.2 Container Orchestration (AWS ECS on Fargate)
- **Runtime**: AWS Fargate (vCPU: 1, Memory: 2 GB per task).
- **Auto-scaling**:
  - Target tracking based on average CPU utilization (70%) and ALB request count per target (1,500 req/min).
  - Minimum instances: 2; Maximum instances: 20 across multiple AZs.
- **Health Checks**:
  - Liveness probe: `GET /health/live` (interval: 15s, timeout: 5s, unhealthy threshold: 3).
  - Readiness probe: `GET /health/ready` (checks DB and Redis connectivity).

### 2.3 Data Storage & Caching
- **Primary Relational Store**: Amazon Aurora PostgreSQL (Serverless v2 / Multi-AZ).
  - KMS-encrypted storage with customer-managed keys (CMK).
  - Automated continuous backups with 35-day point-in-time recovery (PITR).
  - Multi-tenant data segregation with row-level security (RLS) enforcement on `organization_id` and `clinic_id`.
- **Distributed Cache**: Amazon ElastiCache for Redis (Cluster Mode Enabled).
  - 3-node cluster with in-transit and at-rest encryption.
  - Dedicated key namespaces for idempotency locks (`idemp:<key>`), circuit breaker states (`cb:<service>`), and token bucket rate limits.
- **Event Bus & Queues**: Amazon SQS + Dead-Letter Queue (DLQ).
  - Standard FIFO Queue for reading ingestions (`rpm-readings.fifo`).
  - DLQ (`rpm-readings-dlq.fifo`) configured with `maxReceiveCount: 5`.
  - CloudWatch Alarm on DLQ depth $> 0$ with PagerDuty / Ops notification.

---

## 3. Security, PHI & Compliance Controls

### 3.1 HIPAA Compliance
- **Business Associate Agreement (BAA)**: Signed with AWS for all designated services (ECS, Aurora, Redis, SQS, KMS, CloudWatch, S3).
- **Data in Transit**: TLS 1.3 mandatory with strict cipher suites. HTTP strictly redirected to HTTPS.
- **Data at Rest**: AES-256 encryption via AWS KMS with automatic annual key rotation.
- **PHI Masking & Sanitization**: Application layer automatically invokes `PhiSanitizer` before emitting logs or traces to CloudWatch or Datadog.

### 3.2 Secrets Management
- All database credentials, JWT secrets, and third-party API keys are stored in **AWS Secrets Manager** and injected into Fargate task execution environments via IAM role policies. No secrets in Git repositories or Docker images.

### 3.3 Audit Logging & Retention
- All administrative, authentication, and clinical decision events write to immutable security audit tables with SHA-256 event chaining.
- AWS CloudTrail logs all API calls, stored in an S3 bucket with Object Lock (WORM compliance) for 7 years.

---

## 4. CI/CD & Deployment Pipeline

```
Git Push to main
       |
       v
+----------------------------+
|  GitHub Actions Workflow   |
|  - flutter analyze & test  |
|  - npm test & build        |
|  - Trivy Container Scan    |
+----------------------------+
       |
       v
+----------------------------+
| Amazon Elastic Container   |
| Registry (ECR)             |
| - Tagged with Git SHA      |
+----------------------------+
       |
       v
+----------------------------+
| AWS CodeDeploy (Blue/Green)|
| - 10% Canary Shift (5 min) |
| - Automated Rollback on 5xx|
+----------------------------+
```

---

## 5. Disaster Recovery & RPO / RTO
- **Recovery Point Objective (RPO)**: $< 1\text{ minute}$ via Aurora Continuous Backup.
- **Recovery Time Objective (RTO)**: $< 15\text{ minutes}$ via automated ECS task replacement and multi-AZ failover.
- Cross-region disaster recovery replication to secondary region (`us-west-2`) utilizing Aurora Global Database and Terraform IaC definitions.
