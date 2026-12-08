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
        id: json['Id'] as String?,
        homeworkId: json['HomeworkId'] as String? ?? '',
        homeworkTitle: json['HomeworkTitle'] as String? ?? '',
        subjectName: json['SubjectName'] as String? ?? '',
        dueDate: DateTime.parse(json['DueDate'] as String),
        submittedAt: json['SubmittedAt'] != null ? DateTime.tryParse(json['SubmittedAt'] as String) : null,
        studentComments: json['StudentComments'] as String?,
        grade: json['Grade'] as String?,
        remarks: json['Remarks'] as String?,
        status: json['Status'] as String? ?? 'Pending',
        description: json['Description'] as String?,
        className: json['ClassName'] as String?,
        sectionName: json['SectionName'] as String?,
      );

  bool get isDue => submittedAt == null;
  bool get isChecked => grade != null || remarks != null;
}
