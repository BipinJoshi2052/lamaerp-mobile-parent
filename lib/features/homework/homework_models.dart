/// HomeworkSubmissionResponse — one row per homework item for a given student.
class HomeworkItem {
  final String? id; // the submission's own id, null if not yet submitted
  final String homeworkId;
  final String homeworkTitle;
  final String subjectName;
  final DateTime dueDate;
  final DateTime? submittedAt;
  final String? studentComments;
  final String? grade;
  final String? remarks;
  final String status; // backend-defined string, e.g. "Pending" / "Submitted" / "Checked"
  final String? description;
  final String? className;
  final String? sectionName;

  HomeworkItem({
    required this.id,
    required this.homeworkId,
    required this.homeworkTitle,
    required this.subjectName,
    required this.dueDate,
    required this.submittedAt,
    required this.studentComments,
    required this.grade,
    required this.remarks,
    required this.status,
    required this.description,
    required this.className,
    required this.sectionName,
  });

  factory HomeworkItem.fromJson(Map json) => HomeworkItem(
        id: json['id'] as String?,
        homeworkId: json['homeworkId'] as String? ?? '',
        homeworkTitle: json['homeworkTitle'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        dueDate: DateTime.parse(json['dueDate'] as String),
        submittedAt: json['submittedAt'] != null ? DateTime.tryParse(json['submittedAt'] as String) : null,
        studentComments: json['studentComments'] as String?,
        grade: json['grade'] as String?,
        remarks: json['remarks'] as String?,
        status: json['status'] as String? ?? 'Pending',
        description: json['description'] as String?,
        className: json['className'] as String?,
        sectionName: json['sectionName'] as String?,
      );

  bool get isDue => submittedAt == null;
  bool get isChecked => grade != null || remarks != null;
}
