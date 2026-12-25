import '../../models/device_model.dart';
import '../../models/fhir_resource_model.dart';
import '../../models/follow_up_task_model.dart';
import '../../models/health_reading_model.dart';
import '../../models/patient_model.dart';

/// Bidirectional converter transforming RemoteCare clinical domain models
/// into standard HL7 FHIR Release 4 JSON representations with LOINC / SNOMED CT codes.
class FhirConverter {
  /// Converts a PatientModel into a standard FHIR R4 Patient resource
  static FhirResource toFhirPatient(PatientModel patient) {
    final nameParts = patient.name.split(' ');
    final family = nameParts.length > 1 ? nameParts.last : '';
    final given = nameParts.first;

    final json = {
      'resourceType': 'Patient',
      'id': patient.id,
      'identifier': [
        {
          'system': 'http://remotecare.io/mrn',
          'value': patient.medicalRecordNumber ?? 'MRN-${patient.id}',
        }
      ],
      'active': true,
      'name': [
        {
          'use': 'official',
          'family': family,
          'given': [given],
        }
      ],
      'telecom': [
        {'system': 'phone', 'value': patient.phone, 'use': 'mobile'},
        {'system': 'email', 'value': patient.email, 'use': 'home'},
      ],
      'gender': patient.gender.toLowerCase(),
      'birthDate': patient.dateOfBirth ?? '1970-01-01',
      'managingOrganization': {
        'reference': 'Organization/${patient.organizationId ?? "org_metro_health"}',
        'display': 'Metro Health System',
      }
    };

    return FhirResource(resourceType: 'Patient', id: patient.id, rawJson: json);
  }

  /// Converts a HealthReadingModel into standard FHIR R4 Observation resources
  static List<FhirResource> toFhirObservations(HealthReadingModel reading) {
    final resources = <FhirResource>[];

    // 1. Blood Pressure Panel (LOINC 85354-9)
    if (reading.systolic != null && reading.diastolic != null) {
      final bpJson = {
        'resourceType': 'Observation',
        'id': 'obs_bp_${reading.id}',
        'status': 'final',
        'category': [
          {
            'coding': [
              {
                'system': 'http://terminology.hl7.org/CodeSystem/observation-category',
                'code': 'vital-signs',
                'display': 'Vital Signs',
              }
            ]
          }
        ],
        'code': {
          'coding': [
            {
              'system': 'http://loinc.org',
              'code': '85354-9',
              'display': 'Blood pressure panel with all children optional',
            }
          ]
        },
        'subject': {'reference': 'Patient/${reading.patientId}'},
        'effectiveDateTime': reading.observationTimestamp.toIso8601String(),
        'component': [
          {
            'code': {
              'coding': [
                {'system': 'http://loinc.org', 'code': '8480-6', 'display': 'Systolic blood pressure'}
              ]
            },
            'valueQuantity': {
              'value': reading.systolic,
              'unit': 'mmHg',
              'system': 'http://unitsofmeasure.org',
              'code': 'mm[Hg]',
            }
          },
          {
            'code': {
              'coding': [
                {'system': 'http://loinc.org', 'code': '8462-4', 'display': 'Diastolic blood pressure'}
              ]
            },
            'valueQuantity': {
              'value': reading.diastolic,
              'unit': 'mmHg',
              'system': 'http://unitsofmeasure.org',
              'code': 'mm[Hg]',
            }
          }
        ]
      };
      resources.add(FhirResource(resourceType: 'Observation', id: 'obs_bp_${reading.id}', rawJson: bpJson));
    }

    // 2. Heart Rate (LOINC 8867-4)
    if (reading.heartRate != null) {
      final hrJson = {
        'resourceType': 'Observation',
        'id': 'obs_hr_${reading.id}',
        'status': 'final',
        'category': [
          {
            'coding': [
              {
                'system': 'http://terminology.hl7.org/CodeSystem/observation-category',
                'code': 'vital-signs',
                'display': 'Vital Signs',
              }
            ]
          }
        ],
        'code': {
          'coding': [
            {'system': 'http://loinc.org', 'code': '8867-4', 'display': 'Heart rate'}
          ]
        },
        'subject': {'reference': 'Patient/${reading.patientId}'},
        'effectiveDateTime': reading.observationTimestamp.toIso8601String(),
        'valueQuantity': {
          'value': reading.heartRate,
          'unit': 'beats/minute',
          'system': 'http://unitsofmeasure.org',
          'code': '/min',
        }
      };
      resources.add(FhirResource(resourceType: 'Observation', id: 'obs_hr_${reading.id}', rawJson: hrJson));
    }

    return resources;
  }

  /// Converts a DeviceModel into standard FHIR R4 Device resource
  static FhirResource toFhirDevice(DeviceModel device) {
    final json = {
      'resourceType': 'Device',
      'id': device.id,
      'identifier': [
        {'system': 'http://remotecare.io/serial-number', 'value': device.serialNumber}
      ],
      'status': device.status.isConnected ? 'active' : 'inactive',
      'distinctIdentifier': device.serialNumber,
      'manufacturer': 'RemoteCare Medical IoT',
      'modelNumber': device.modelNumber ?? 'RC-RPM-100',
      'type': {
        'coding': [
          {
            'system': 'http://snomed.info/sct',
            'code': '466086009',
            'display': device.name,
          }
        ]
      },
      'patient': {'reference': 'Patient/${device.patientId}'},
    };
    return FhirResource(resourceType: 'Device', id: device.id, rawJson: json);
  }

  /// Converts a FollowUpTaskModel into standard FHIR R4 Task resource
  static FhirResource toFhirTask(FollowUpTaskModel task) {
    final json = {
      'resourceType': 'Task',
      'id': task.id,
      'status': task.isCompleted ? 'completed' : 'in-progress',
      'intent': 'order',
      'priority': task.priority.name,
      'description': task.title,
      'for': {'reference': 'Patient/${task.patientId}'},
      'authoredOn': task.createdAt.toIso8601String(),
      'executionPeriod': {'end': task.dueDate.toIso8601String()},
    };
    return FhirResource(resourceType: 'Task', id: task.id, rawJson: json);
  }

  /// Wraps a list of FHIR resources into a standard FHIR Searchset Bundle
  static FhirBundle createBundle(List<FhirResource> resources) {
    return FhirBundle(
      id: 'bundle_${DateTime.now().millisecondsSinceEpoch}',
      total: resources.length,
      entry: resources,
    );
  }
}
