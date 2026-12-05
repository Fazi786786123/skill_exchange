import 'package:flutter/foundation.dart';
import '../models.dart';

class AppState extends ChangeNotifier {
  String currentUserName = 'Student User';
  String currentUserDepartment = 'BS Software Engineering';
  String currentUserBio = 'Learning and sharing practical student skills.';

  final List<StudentSkill> _skills = [
    StudentSkill(
      id: 's1',
      title: 'Flutter UI Basics',
      category: 'Programming',
      level: 'Beginner',
      description: 'Widgets, layouts, buttons, and building clean screens.',
      providerName: 'Amaan',
    ),
    StudentSkill(
      id: 's2',
      title: 'SQL Queries & Joins',
      category: 'Database',
      level: 'Intermediate',
      description: 'SELECT, JOINs, grouping, and designing clean tables.',
      providerName: 'Danyal',
    ),
    StudentSkill(
      id: 's3',
      title: 'Wireframing & Layout Tips',
      category: 'Design',
      level: 'Beginner',
      description: 'Spacing, contrast, and simple mobile screen flow.',
      providerName: 'Saad',
    ),
  ];

  final List<SkillRequest> _requests = [];
  final List<SessionInfo> _sessions = [];

  List<StudentSkill> get skills => List.unmodifiable(_skills);
  List<SkillRequest> get requests => List.unmodifiable(_requests);
  List<SessionInfo> get sessions => List.unmodifiable(_sessions);

  void updateProfile({
    required String name,
    required String department,
    required String bio,
  }) {
    if (name.trim().isNotEmpty) currentUserName = name.trim();
    if (department.trim().isNotEmpty) currentUserDepartment = department.trim();
    if (bio.trim().isNotEmpty) currentUserBio = bio.trim();
    notifyListeners();
  }

  void addSkill({
    required String title,
    required String category,
    required String level,
    required String description,
  }) {
    final skill = StudentSkill(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      category: category.trim(),
      level: level,
      description: description.trim(),
      providerName: currentUserName,
    );
    _skills.insert(0, skill);
    notifyListeners();
  }

  List<StudentSkill> searchSkills(String query, String selectedCategory) {
    return _skills.where((skill) {
      final matchesCategory =
          selectedCategory == 'All' || skill.category == selectedCategory;
      final q = query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          skill.title.toLowerCase().contains(q) ||
          skill.category.toLowerCase().contains(q) ||
          skill.providerName.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void sendRequest(StudentSkill skill) {
    final alreadyPending = _requests.any(
          (r) =>
      r.skillId == skill.id &&
          r.learnerName == currentUserName &&
          r.status == 'Pending',
    );
    if (alreadyPending) return;

    _requests.insert(
      0,
      SkillRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        skillId: skill.id,
        skillTitle: skill.title,
        providerName: skill.providerName,
        learnerName: currentUserName,
      ),
    );
    notifyListeners();
  }

  void updateRequestStatus(String requestId, String newStatus) {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    _requests[index].status = newStatus;
    notifyListeners();
  }

  void saveSession({
    required SkillRequest request,
    required String mode,
    required String dateTimeText,
    required String linkOrLocation,
  }) {
    _sessions.insert(
      0,
      SessionInfo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requestId: request.id,
        skillTitle: request.skillTitle,
        mode: mode,
        dateTimeText: dateTimeText.trim(),
        linkOrLocation: linkOrLocation.trim(),
      ),
    );
    notifyListeners();
  }

  void addFeedback(String sessionId, int rating, String comment) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;
    _sessions[index].rating = rating;
    _sessions[index].feedbackComment = comment.trim();
    notifyListeners();
  }
}