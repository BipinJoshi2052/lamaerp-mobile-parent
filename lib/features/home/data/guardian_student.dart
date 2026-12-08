/// GET /api/sis/guardians/me/students' response shape (GuardianStudentDto).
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
  });

  factory GuardianStudent.fromJson(Map json) => GuardianStudent(
        studentId: json['StudentId'] as String,
        studentUserId: json['StudentUserId'] as String,
        studentName: json['StudentName'] as String? ?? '',
        classId: json['ClassId'] as String? ?? '',
        className: json['ClassName'] as String?,
        sectionId: json['SectionId'] as String? ?? '',
        sectionName: json['SectionName'] as String?,
        relation: json['Relation'] as String?,
        isPrimaryContact: json['IsPrimaryContact'] as bool? ?? false,
      );

  String get classSection => [className, sectionName].where((e) => e != null && e.isNotEmpty).join(' ');
}
