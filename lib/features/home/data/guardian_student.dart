/// The student whose data is on screen: one of a guardian's children
/// (GET /api/sis/guardians/me/students), or the signed-in student themselves ([fromSelf]).
class GuardianStudent {
  final String studentId;
  final String studentUserId;
  final String studentName;
  final String classId;
  final String? className;
  final String sectionId;
  final String? sectionName;
  final String? relation;
  final bool isPrimaryContact;
  final String? photoUrl;

  /// As typed in the school's records. Null when it isn't filled in.
  final String? gender;

  GuardianStudent({
    required this.studentId,
    required this.studentUserId,
    required this.studentName,
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    required this.relation,
    required this.isPrimaryContact,
    required this.photoUrl,
    required this.gender,
  });

  factory GuardianStudent.fromJson(Map json) => GuardianStudent(
        studentId: json['studentId'] as String,
        studentUserId: json['studentUserId'] as String,
        studentName: json['studentName'] as String? ?? '',
        classId: json['classId'] as String? ?? '',
        className: json['className'] as String?,
        sectionId: json['sectionId'] as String? ?? '',
        sectionName: json['sectionName'] as String?,
        relation: json['relation'] as String?,
        isPrimaryContact: json['isPrimaryContact'] as bool? ?? false,
        photoUrl: (json['thumbUrl'] ?? json['photoUrl']) as String?,
        gender: json['gender'] as String?,
      );

  /// GET /api/sis/students/me's response shape (StudentDto).
  factory GuardianStudent.fromSelf(Map json) => GuardianStudent(
        studentId: json['id'] as String,
        studentUserId: json['userId'] as String,
        studentName: json['name'] as String? ?? '',
        classId: json['classId'] as String? ?? '',
        className: json['className'] as String?,
        sectionId: json['sectionId'] as String? ?? '',
        sectionName: json['sectionName'] as String?,
        relation: null,
        isPrimaryContact: false,
        photoUrl: (json['thumbUrl'] ?? json['photoUrl']) as String?,
        gender: json['gender'] as String?,
      );

  /// For tight spaces and lists of several children.
  String get firstName => studentName.trim().split(RegExp(r'\s+')).first;

  String get classSection => [className, sectionName].where((e) => e != null && e.isNotEmpty).join(' ');
}
