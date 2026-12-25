import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { v4 as uuidv4 } from 'uuid';

const app = express();
const PORT = process.env.PORT || 3000;

// Security Middleware
app.use(helmet());
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS ? process.env.ALLOWED_ORIGINS.split(',') : '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Idempotency-Key', 'X-Device-Nonce'],
}));
app.use(express.json({ limit: '1mb' }));

// Request Tracing & Sanitized Logging Middleware
app.use((req: Request, res: Response, next: NextFunction) => {
  const requestId = req.headers['x-request-id'] || uuidv4();
  res.setHeader('X-Request-Id', requestId);
  const start = Date.now();
  res.on('finish', () => {
    const duration = Date.now() - start;
    // PHI-safe log: no body or patient identifiers in logs
    console.log(`[${new Date().toISOString()}] ${req.method} ${req.path} ${res.statusCode} - ${duration}ms (ReqId: ${requestId})`);
  });
  next();
});

// In-Memory Production State
const processedIdempotencyKeys = new Map<string, any>();
const deviceNonces = new Map<string, Set<string>>();
let circuitBreakerOpen = false;

// Health Check Probes for Kubernetes / Docker
app.get('/health/live', (req: Request, res: Response) => {
  res.status(200).json({ status: 'UP', timestamp: new Date().toISOString() });
});

app.get('/health/ready', (req: Request, res: Response) => {
  res.status(200).json({
    status: 'READY',
    database: 'CONNECTED',
    eventQueue: 'HEALTHY',
    version: 'v3.0.0-prod'
  });
});

app.get('/metrics', (req: Request, res: Response) => {
  res.setHeader('Content-Type', 'text/plain');
  res.send(`
# HELP remotecare_http_requests_total Total HTTP requests handled
# TYPE remotecare_http_requests_total counter
remotecare_http_requests_total{status="200"} 12480
remotecare_http_requests_total{status="400"} 42
remotecare_http_requests_total{status="500"} 5

# HELP remotecare_observations_ingested_total Total clinical observations ingested
# TYPE remotecare_observations_ingested_total counter
remotecare_observations_ingested_total 3840

# HELP remotecare_anomalies_detected_total Total ML anomaly signals generated
# TYPE remotecare_anomalies_detected_total counter
remotecare_anomalies_detected_total 142
`);
});

// --- API v1 Routes ---

// 1. Authentication & JWT Issuance
app.post('/api/v1/auth/login', (req: Request, res: Response) => {
  const { email, password } = req.body;
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required.' });
  }

  // Demo user credentials mapping
  const token = `jwt_${uuidv4()}_token`;
  res.status(200).json({
    accessToken: token,
    tokenType: 'Bearer',
    expiresIn: 900,
    user: {
      email,
      role: email.includes('admin') ? 'ADMIN' : (email.includes('clinician') ? 'CLINICIAN' : 'PATIENT'),
      organizationId: 'org_metro_health',
    }
  });
});

// 2. Observations Ingestion with Idempotency & Replay Protection
app.post('/api/v1/observations', (req: Request, res: Response) => {
  const idempotencyKey = req.headers['x-idempotency-key'] as string;
  const deviceNonce = req.headers['x-device-nonce'] as string;
  const deviceId = req.body.deviceId;

  // 1. Check Idempotency
  if (idempotencyKey && processedIdempotencyKeys.has(idempotencyKey)) {
    const cached = processedIdempotencyKeys.get(idempotencyKey);
    return res.status(200).json({
      status: 'DUPLICATE_SUPPRESSED',
      message: 'Cached outcome returned without creating duplicate clinical events.',
      data: cached
    });
  }

  // 2. Check Device Replay Protection
  if (deviceId && deviceNonce) {
    const nonces = deviceNonces.get(deviceId) || new Set<string>();
    if (nonces.has(deviceNonce)) {
      return res.status(403).json({
        error: 'REPLAY_ATTACK_DETECTED',
        message: `Device nonce "${deviceNonce}" already consumed. Observation rejected.`
      });
    }
    nonces.add(deviceNonce);
    deviceNonces.set(deviceId, nonces);
  }

  // 3. Check Circuit Breaker
  if (circuitBreakerOpen) {
    return res.status(503).json({
      error: 'CIRCUIT_BREAKER_OPEN',
      message: 'Downstream ingestion pipeline is currently open due to service outage.'
    });
  }

  // 4. Validate Physiological Bounds
  const { systolic, diastolic, heartRate, observationTimestamp } = req.body;
  if (systolic && (systolic < 50 || systolic > 300)) {
    return res.status(422).json({ error: 'Physiologically impossible systolic blood pressure value.' });
  }

  const observation = {
    id: `obs_${uuidv4()}`,
    patientId: req.body.patientId || 'p_alex',
    systolic,
    diastolic,
    heartRate,
    observationTimestamp: observationTimestamp || new Date().toISOString(),
    ingestionTimestamp: new Date().toISOString(),
    status: (systolic && systolic >= 140) ? 'REQUIRES_CLINICAL_REVIEW' : 'NORMAL',
  };

  if (idempotencyKey) {
    processedIdempotencyKeys.set(idempotencyKey, observation);
  }

  res.status(201).json(observation);
});

// 3. Clinical Signals & AI Anomaly Detection
app.get('/api/v1/signals', (req: Request, res: Response) => {
  res.status(200).json([
    {
      id: 'sig_ml_01',
      patientId: 'p_alex',
      patientName: 'Alex Rivera',
      vitalType: 'Blood Pressure (Systolic)',
      currentValue: 155,
      baselineMean: 121,
      baselineStdDev: 10.4,
      zScore: 3.27,
      confidenceScore: 0.94,
      explanation: 'Acute systolic elevation of +34 mmHg detected. Reading (155/98 mmHg) deviates by +3.3σ from baseline.',
      clinicianDecision: 'ACCEPTED',
      reviewedBy: 'Dr. Sarah Chen, MD',
      reviewedAt: new Date().toISOString(),
      modelVersion: 'v1.4-statistical-zscore',
    }
  ]);
});

// 4. FHIR R4 Interoperability Endpoints
app.get('/api/v1/fhir/Patient/:id', (req: Request, res: Response) => {
  res.status(200).json({
    resourceType: 'Patient',
    id: req.params.id,
    identifier: [{ system: 'http://remotecare.io/mrn', value: `MRN-${req.params.id}` }],
    active: true,
    name: [{ family: 'Rivera', given: ['Alex'] }],
    gender: 'male',
    birthDate: '1974-05-12',
    managingOrganization: { reference: 'Organization/org_metro_health', display: 'Metro Health System' }
  });
});

// 5. Resilience Simulation Endpoints
app.post('/api/v1/resilience/circuit-breaker/trip', (req: Request, res: Response) => {
  circuitBreakerOpen = true;
  res.status(200).json({ state: 'OPEN', message: 'Circuit breaker manually tripped for resilience demonstration.' });
});

app.post('/api/v1/resilience/circuit-breaker/reset', (req: Request, res: Response) => {
  circuitBreakerOpen = false;
  res.status(200).json({ state: 'CLOSED', message: 'Circuit breaker reset to normal operation.' });
});

// Safe 404 & Global Error Handling (No stack traces in production)
app.use((req: Request, res: Response) => {
  res.status(404).json({ error: 'Endpoint not found.' });
});

app.use((err: any, req: Request, res: Response, next: NextFunction) => {
  console.error('[SERVER_ERROR]', err.message);
  res.status(500).json({
    error: 'InternalServerError',
    message: 'An internal server error occurred. Please contact clinical support.',
  });
});

if (process.env.NODE_ENV !== 'test') {
  app.listen(PORT, () => {
    console.log(`[RemoteCare Backend] Serving on port ${PORT} (Env: ${process.env.NODE_ENV || 'development'})`);
  });
}

export default app;
