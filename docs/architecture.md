# RemoteCare Enterprise Platform Architecture

## 1. Executive Summary
**RemoteCare** is an enterprise-grade Remote Patient Monitoring (RPM) and Chronic Care Operations platform designed to support multi-disciplinary care teams (Clinicians, Nurses, Monitoring Staff, Caregivers) in managing chronic patient cohorts safely and at scale.

---

## 2. System Architecture Overview

```
                          ┌──────────────────────────────────────────────┐
                          │               CLIENT LAYER                   │
                          │   Flutter Mobile (Android, iOS) & Web App    │
                          │  - Patient & Caregiver Portals               │
                          │  - Clinician Triage & Operations Dashboard   │
                          │  - Admin & Engineering Resilience Hub        │
                          └──────────────────────┬───────────────────────┘
                                                 │ HTTPS / TLS 1.3
                                                 ▼
                          ┌──────────────────────────────────────────────┐
                          │             API GATEWAY LAYER                │
                          │  - Rate Limiting (Token Bucket)              │
                          │  - Helmet Security Headers & CORS            │
                          │  - JWT Bearer Authentication & Refresh       │
                          │  - Request ID Tracing & PHI-Safe Logging     │
                          └──────────────────────┬───────────────────────┘
                                                 │
                                                 ▼
                          ┌──────────────────────────────────────────────┐
                          │             APPLICATION SERVICES             │
                          │  - AuthService & Brute-Force Lockout Guard   │
                          │  - RbacPolicy (Object & Tenant Isolation)    │
                          │  - ConsentService (HIPAA/GDPR Compliance)    │
                          │  - AuditService (Immutable Access Log)       │
                          └──────────────────────┬───────────────────────┘
                                                 │
                                                 ▼
                          ┌──────────────────────────────────────────────┐
                          │          CORE INTELLIGENCE & ENGINES         │
                          │  - MonitoringEngine (Personalized Limits)    │
                          │  - AnomalyDetectionEngine (Z-Score ML)       │
                          │  - CircuitBreaker (Carrier Outage Shield)    │
                          │  - IdempotencyManager (Replay & Dedupe)      │
                          │  - ReconciliationService (Telemetry Match)   │
                          │  - FhirConverter (HL7 FHIR R4 Serialization) │
                          └──────────────────────┬───────────────────────┘
                                                 │
                                                 ▼
                          ┌──────────────────────────────────────────────┐
                          │               DATA & QUEUE LAYER             │
                          │  - PostgreSQL 16 (Relational & Audit DB)     │
                          │  - Redis 7 (Idempotency Cache & Event Stream)│
                          │  - RetryQueue & Dead-Letter Queue (DLQ)      │
                          └──────────────────────────────────────────────┘
```

---

## 3. Clean Architecture Layering

1. **Presentation Layer**:
   - Built on Flutter & Material 3.
   - Strictly reactive views using `Provider` state management.
   - Zero hardcoded clinical logic; presents signals, explainability metrics, and triage states.

2. **Security & Governance Layer**:
   - Centralized RBAC matrix: `PATIENT`, `CAREGIVER`, `NURSE`, `CLINICIAN`, `MONITORING_STAFF`, `ADMIN`.
   - Tenant isolation barrier ensuring multi-hospital data segregation.
   - PHI/PII sanitization across all output streams.

3. **Domain Layer**:
   - Pure domain models (`PatientModel`, `HealthReadingModel`, `MonitoringPlanModel`, `AnomalySignal`, `ConsentRecord`).
   - Standardized HL7 FHIR R4 interoperability mappings.

4. **Resilience & Infrastructure Layer**:
   - Circuit Breakers (`CLOSED`, `OPEN`, `HALF_OPEN`) preventing cascading external service failure.
   - Idempotency manager using 24h key deduping and cryptographic nonces.
   - Exponential backoff retry queue with Dead-Letter Queue (DLQ) routing.
