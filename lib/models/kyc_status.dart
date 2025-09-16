
class KycStatus {

  String? applicantId;
  bool info;
  bool selfie;
  bool identity;
  bool address;
  bool completed;
  bool rejected;
  String? reason;
  Map data;

  KycStatus({
    required this.applicantId,
    required this.info,
    required this.selfie,
    required this.identity,
    required this.address,
    required this.completed,
    required this.rejected,
    required this.reason,
    required this.data
  });

  factory KycStatus.fromJsn(Map jsn) => KycStatus(
    applicantId: jsn['applicant_id'],
    info: jsn['info'],
    selfie: jsn['selfie'],
    identity: jsn['document'],
    address: jsn['proof_of_address'],
    completed: jsn['completed']??false,
    rejected: jsn['rejected'],
    reason: jsn['reason'],
    data: jsn['data']
  );

  Map<String, dynamic> toJson() => {
    'applicant_id': applicantId,
    'info': info,
    'selfie': selfie,
    'document': identity,
    'proof_of_address': address,
    'completed': completed,
    'rejected': rejected,
    'reason': reason,
    'data': data
  };

}