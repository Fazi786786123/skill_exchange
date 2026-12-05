class StudentSkill {
  final String id;
  final String title;
  final String category;
  final String level; // Beginner, Intermediate, Advanced
  final String description;
  final String providerName;

  StudentSkill({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.description,
    required this.providerName,
  });
}

class SkillRequest {
  final String id;
  final String skillId;
  final String skillTitle;
  final String providerName;
  final String learnerName;
  String status; // Pending, Accepted, Rejected

  SkillRequest({
    required this.id,
    required this.skillId,
    required this.skillTitle,
    required this.providerName,
    required this.learnerName,
    this.status = 'Pending',
  });
}

class SessionInfo {
  final String id;
  final String requestId;
  final String skillTitle;
  final String mode; // Online or Face-to-Face
  final String dateTimeText;
  final String linkOrLocation;
  int? rating;
  String? feedbackComment;

  SessionInfo({
    required this.id,
    required this.requestId,
    required this.skillTitle,
    required this.mode,
    required this.dateTimeText,
    required this.linkOrLocation,
    this.rating,
    this.feedbackComment,
  });
}