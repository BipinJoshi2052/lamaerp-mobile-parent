import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/features/exams/exam_models.dart';

void main() {
  StudentExam exam(String id, String start, String end) =>
      StudentExam.fromJson({'examId': id, 'name': id, 'startDate': start, 'endDate': end});

  test('ongoing first, then soonest upcoming, then latest finished', () {
    final today = DateTime(2026, 12, 25, 14);
    final sorted = StudentExam.sorted([
      exam('old', '2026-05-01', '2026-05-05'),
      exam('later', '2027-03-01', '2027-03-05'),
      exam('recent', '2026-11-01', '2026-11-05'),
      exam('now', '2026-12-20', '2026-12-25'),
      exam('soon', '2027-01-10', '2027-01-12'),
    ], today);
    expect(sorted.map((e) => e.id), ['now', 'soon', 'later', 'recent', 'old']);
  });

  final bands = [
    GradeBand.fromJson({'grade': 'A+', 'minPercent': 90, 'maxPercent': 100}),
    GradeBand.fromJson({'grade': 'A', 'minPercent': 80, 'maxPercent': 90}),
    GradeBand.fromJson({'grade': 'NG', 'minPercent': 0, 'maxPercent': 35}),
  ];

  test('grade bands: the boundary belongs to the higher band, and 100% is the top one', () {
    expect(gradeFor(100, bands), 'A+');
    expect(gradeFor(90, bands), 'A+');
    expect(gradeFor(89.99, bands), 'A');
    expect(gradeFor(50, bands), isNull); // a gap in the school's scale
    expect(gradeFor(50, const []), isNull);
  });

  Map<String, Object?> card({String type = 'terminal', Map<String, Object?> extra = const {}}) => {
        'exam': {'name': 'First Term', 'type': type},
        'scale': {
          'entries': [
            {'grade': 'A+', 'minPercent': 90, 'maxPercent': 100},
            {'grade': 'B', 'minPercent': 0, 'maxPercent': 90},
          ],
        },
        'summary': {'percent': 92.0, 'gpa': 3.8, 'rank': 2, 'division': 'Distinction', 'isFail': false},
        ...extra,
      };

  test('subject marks, absence and failing', () {
    final c = ReportCard.fromJson(card(extra: {
      'subjects': [
        {'id': 's1', 'subjectName': 'Maths', 'fullMarks': 100, 'passMarks': 40, 'hasPractical': false},
        {'id': 's2', 'subjectName': 'Science', 'fullMarks': 100, 'passMarks': 40, 'hasPractical': true},
        {'id': 's3', 'subjectName': 'Nepali', 'fullMarks': 100, 'passMarks': 40, 'hasPractical': false},
      ],
      'marks': [
        {'examSubjectId': 's1', 'theoryMarks': 95, 'totalMarks': 95, 'isAbsent': false},
        {'examSubjectId': 's2', 'theoryMarks': 20, 'practicalMarks': 10, 'totalMarks': 30, 'isAbsent': false},
        {'examSubjectId': 's3', 'isAbsent': true},
      ],
    }));
    expect(c.subjects.map((s) => s.isFail), [false, true, true]);
    expect(c.subjects[0].grade, 'A+');
    expect(c.subjects[0].practical, isNull);
    expect(c.subjects[1].practical, 10);
    expect(c.subjects[2].isAbsent, isTrue);
    expect(c.overallGrade, 'A+');
  });

  test('figures the school hides on its template stay hidden', () {
    final c = ReportCard.fromJson(card(extra: {
      'template': {
        'gradingDisplay': {'showGpa': false},
      },
    }));
    expect(c.showGpa, isFalse);
    expect(c.showPercent, isTrue);
  });

  test('early-grades card shows levels or marks per skill, and no percentage', () {
    final c = ReportCard.fromJson(card(type: 'learning', extra: {
      'subjects': [
        {'id': 's1', 'subjectName': 'English'},
      ],
      'competencies': [
        {
          'examSubjectId': 's1',
          'areas': [
            {
              'name': 'Reading',
              'indicators': [
                {'id': 'i1', 'name': 'Reads words'},
                {'id': 'i2', 'name': 'Reads lines', 'fullMarks': 5},
                {'id': 'i3', 'name': 'Reads pages'},
              ],
            },
          ],
        },
      ],
      'indicatorMarks': [
        {'learningIndicatorId': 'i1', 'achievementLevelId': 'l1'},
        {'learningIndicatorId': 'i2', 'marks': 4.5},
      ],
      'achievementLevels': [
        {'id': 'l1', 'label': 'Achieved'},
      ],
    }));
    expect(c.skills.single.areas.single.skills.map((s) => s.value), ['Achieved', '4.5 / 5', '-']);
    expect(c.showPercent, isFalse);
  });

  test('marks are shown without pointless zeros', () {
    expect(formatMarks(70), '70');
    expect(formatMarks(100), '100');
    expect(formatMarks(72.5), '72.5');
    expect(formatMarks(0), '0');
  });
}
