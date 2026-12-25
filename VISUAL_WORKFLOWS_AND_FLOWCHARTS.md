# RemoteCare: Visual Workflows & Flowchart Documentation

Here are the visual architecture diagrams and clinical decision tree flowcharts for the RemoteCare platform.

---

## 1. End-to-End Closed-Loop Monitoring Workflow

This diagram outlines the sequential lifecycle of telemetry data — from patient hardware ingestion to EHR billing documentation.

![Closed-Loop Remote Patient Monitoring Workflow](file:///C:/Users/navee/.gemini/antigravity-ide/brain/05ef7649-9b9f-4dda-ba5b-9b4cedfea95f/remotecare_workflow_diagram_1792083846852.jpg)

### Workflow Breakdown
1. **RPM Device Telemetry & Vital Reading Input**:
   * Continuous biometrics collected via Bluetooth / IoT cuffs (Blood pressure, Heart rate, SpO2, Glucose, Weight).
   * Manual patient check-in fallback with real-time range validation.
2. **Automated Clinical Rule Engine & Threshold Evaluation**:
   * Instant comparison against patient-specific baseline care plans.
   * Multi-reading delta jump detection (e.g. $\ge 18\text{ mmHg}$ systolic spike).
3. **Intelligent Signal Triage & Risk Stratification**:
   * Automatic categorization into *Normal*, *Attention*, or *Requires Review*.
   * Eliminates alert fatigue by filtering non-critical routine variations.
4. **Clinical Action & Caregiver SMS Dispatch**:
   * Attending clinicians review the flagged signal and order follow-up tasks.
   * Automated caregiver SMS updates keep family advocates informed.
5. **EHR Export & CPT Billing Documentation**:
   * Generates Medicare CPT 99453 / 99454 clinical PDF telemetry summaries with verifiable timestamps.

---

## 2. Technical Clinical Decision Flowchart

This decision tree details how the deterministic engine branches telemetry events into routine care plans versus emergency clinical triage.

![Clinical Decision Flowchart](file:///C:/Users/navee/.gemini/antigravity-ide/brain/05ef7649-9b9f-4dda-ba5b-9b4cedfea95f/remotecare_detailed_flowchart_1792083888591.jpg)

### Key Decision Branches
* **Branch A (In-Range Baseline)**:
  $$\text{Telemetry} \le \text{Threshold Ceiling} \longrightarrow \text{Trend Line Analytics} \longrightarrow \text{Routine Care Protocol}$$
* **Branch B (Threshold / Delta Spike Detected)**:
  $$\text{Telemetry} > \text{Ceiling} \text{ or Jump} \ge 18\text{ mmHg} \longrightarrow \text{Monitoring Signal Generated}$$
  * $\rightarrow$ **Urgent Red**: Immediate Physician Triage Queue + automated Caregiver SMS alert + Follow-up Task creation.
  * $\rightarrow$ **Attention Amber**: Flagged for next care team review cycle + patient lifestyle recommendation.
