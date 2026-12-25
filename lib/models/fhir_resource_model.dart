/// HL7 FHIR R4 standard-compliant resource representations
/// for clinical interoperability with EHRs (Epic, Cerner, etc.).
class FhirResource {
  final String resourceType;
  final String id;
  final Map<String, dynamic> rawJson;

  const FhirResource({
    required this.resourceType,
    required this.id,
    required this.rawJson,
  });

  Map<String, dynamic> toJson() => rawJson;

  factory FhirResource.fromJson(Map<String, dynamic> json) => FhirResource(
        resourceType: json['resourceType'] as String? ?? 'Resource',
        id: json['id'] as String? ?? '',
        rawJson: json,
      );
}

class FhirBundle {
  final String id;
  final String type;
  final int total;
  final List<FhirResource> entry;

  const FhirBundle({
    required this.id,
    this.type = 'searchset',
    required this.total,
    required this.entry,
  });

  Map<String, dynamic> toJson() => {
        'resourceType': 'Bundle',
        'id': id,
        'type': type,
        'total': total,
        'entry': entry.map((e) => {'resource': e.toJson()}).toList(),
      };
}
