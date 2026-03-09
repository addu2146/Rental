enum InquiryStatus { pending, replied, closed }

class InquiryModel {
  final String id;
  final String propertyId;
  final String studentId;
  final String? message;
  final InquiryStatus status;
  final String? ownerReply;
  final DateTime createdAt;

  const InquiryModel({
    required this.id,
    required this.propertyId,
    required this.studentId,
    required this.status,
    required this.createdAt,
    this.message,
    this.ownerReply,
  });

  factory InquiryModel.fromJson(Map<String, dynamic> json) {
    return InquiryModel(
      id: json['id'] as String,
      propertyId: json['property_id'] as String,
      studentId: json['student_id'] as String,
      message: json['message'] as String?,
      status: InquiryStatus.values.firstWhere(
        (s) => s.name == (json['status'] as String? ?? 'pending'),
        orElse: () => InquiryStatus.pending,
      ),
      ownerReply: json['owner_reply'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'student_id': studentId,
      'message': message,
      'status': status.name,
      'owner_reply': ownerReply,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
