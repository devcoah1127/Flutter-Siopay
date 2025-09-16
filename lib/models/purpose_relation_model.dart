class PurposeReasonModel {
  final Map<String, String> reasons;
  final Map<String, String> relation;

  PurposeReasonModel({
    required this.reasons,
    required this.relation,
  });

  factory PurposeReasonModel.fromJson(Map<String, dynamic> json) {
    return PurposeReasonModel(
      reasons: Map<String, String>.from(json['reasons'] ?? {}),
      relation: Map<String, String>.from(json['relation'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reasons': reasons,
      'relation': relation,
    };
  }
}
