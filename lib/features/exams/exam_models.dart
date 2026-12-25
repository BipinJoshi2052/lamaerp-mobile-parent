DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

double _num(Object? v) => (v as num?)?.toDouble() ?? 0;

double? _numOrNull(Object? v) => (v as num?)?.toDouble();

List<Map> _maps(Object? v) => ((v as List?) ?? const []).map((e) => e as Map).toList();

/// "72", "72.5", "72.25": marks without pointless zeros.
String formatMarks(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

enum ExamPhase { ongoing, upcoming, finished }

class ExamSitting {
  final String subject;
  final DateTime? date;
  final String time; // "10:00", or whatever the school typed
  final String venue;

  ExamSitting.fromJson(Map json)
      : subject = json['subjectName'] as String? ?? '',
        date = _date(json['examDate']),
        time = json['examTime'] as String? ?? '',
        venue = json['venue'] as String? ?? '';
}

/// One published exam with its timetable (StudentExamDto).
class StudentExam {
  final String id, name;
  final DateTime startDate, endDate;
  final bool resultPublished;
  final List<ExamSitting> schedule;

  StudentExam.fromJson(Map json)
      : id = json['examId'] as String,
        name = json['name'] as String? ?? '',
        startDate = DateTime.parse(json['startDate'] as String),
        endDate = DateTime.parse(json['endDate'] as String),
        resultPublished = json['resultPublished'] as bool? ?? false,
        schedule = _maps(json['schedule']).map(ExamSitting.fromJson).toList();

  ExamPhase phaseOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    if (d.isBefore(startDate)) return ExamPhase.upcoming;
    return d.isAfter(endDate) ? ExamPhase.finished : ExamPhase.ongoing;
  }

  /// What matters now comes first: ongoing, then the soonest upcoming, then the latest finished.
  static List<StudentExam> sorted(List<StudentExam> exams, DateTime today) {
    return [...exams]..sort((a, b) {
        final pa = a.phaseOn(today), pb = b.phaseOn(today);
        if (pa != pb) return pa.index.compareTo(pb.index);
        return pa == ExamPhase.finished ? b.startDate.compareTo(a.startDate) : a.startDate.compareTo(b.startDate);
      });
  }
}

class GradeBand {
  final String grade;
  final double min, max;
  GradeBand.fromJson(Map json)
      : grade = json['grade'] as String? ?? '',
        min = _num(json['minPercent']),
        max = _num(json['maxPercent']);
}

/// The letter grade for a percentage, found the way the portal's report card does it: a band runs
/// from its minimum up to, but not including, its maximum, except that the top band includes 100%.
String? gradeFor(double percent, List<GradeBand> bands) {
  if (bands.isEmpty) return null;
  final ceiling = bands.map((b) => b.max).reduce((a, b) => a > b ? a : b);
  if (percent >= ceiling) return bands.reduce((a, b) => b.min > a.min ? b : a).grade;
  for (final b in bands) {
    if (percent >= b.min && percent < b.max) return b.grade;
  }
  return null;
}

class SubjectResult {
  final String subject;
  final double fullMarks, passMarks, total;
  final double? theory, practical;
  final bool isAbsent, isFail;
  final String? grade;

  const SubjectResult({
    required this.subject,
    required this.fullMarks,
    required this.passMarks,
    required this.total,
    required this.theory,
    required this.practical,
    required this.isAbsent,
    required this.isFail,
    required this.grade,
  });
}

/// One skill on an early-grades report card. Scored in marks or with a word such as "Achieved".
class SkillResult {
  final String name, value;
  const SkillResult(this.name, this.value);
}

class SkillArea {
  final String name;
  final List<SkillResult> skills;
  const SkillArea(this.name, this.skills);
}

class SkillSubject {
  final String subject;
  final List<SkillArea> areas;
  const SkillSubject(this.subject, this.areas);
}

/// A past exam that counts towards a combined final result.
class WeightedPart {
  final String? name; // null for the exam being viewed
  final double weight, percent;
  const WeightedPart(this.name, this.weight, this.percent);
}

class ResultSummary {
  final double obtained, fullMarks, percent, gpa;
  final String division;
  final bool isFail;
  final int rank;

  ResultSummary.fromJson(Map json)
      : obtained = _num(json['obtained']),
        fullMarks = _num(json['fullMarks']),
        percent = _num(json['percent']),
        gpa = _num(json['gpa']),
        division = json['division'] as String? ?? '',
        isFail = json['isFail'] as bool? ?? false,
        rank = json['rank'] as int? ?? 0;
}

/// GET .../exams/{examId}/report-card (StudentReportCardDto), reduced to what the app shows.
class ReportCard {
  final String examName, studentName, className, sectionName, rollNo;
  final String? symbolNo, overallGrade;
  final ResultSummary? summary;
  final int totalStudents, workingDays;

  /// Null when the school doesn't enter attendance for the exam. The server's working days are only
  /// an estimate then, so nothing is shown.
  final int? presentDays;

  final List<SubjectResult> subjects;
  final List<SkillSubject> skills;
  final List<WeightedPart> weightedParts;

  /// Schools choose on their report-card template which overall figures families see.
  final bool showPercent, showGpa, showGrade, showResult, showDivision;

  const ReportCard._({
    required this.examName,
    required this.studentName,
    required this.className,
    required this.sectionName,
    required this.rollNo,
    required this.symbolNo,
    required this.overallGrade,
    required this.summary,
    required this.totalStudents,
    required this.workingDays,
    required this.presentDays,
    required this.subjects,
    required this.skills,
    required this.weightedParts,
    required this.showPercent,
    required this.showGpa,
    required this.showGrade,
    required this.showResult,
    required this.showDivision,
  });

  factory ReportCard.fromJson(Map json) {
    final exam = json['exam'] as Map;
    final isSkills = exam['type'] == 'learning';
    final bands = _maps((json['scale'] as Map?)?['entries']).map(GradeBand.fromJson).toList();
    final summaryJson = json['summary'] as Map?;
    final summary = summaryJson == null ? null : ResultSummary.fromJson(summaryJson);
    final display = ((json['template'] as Map?)?['gradingDisplay'] as Map?) ?? const {};
    bool shows(String key) => display[key] as bool? ?? true;

    return ReportCard._(
      examName: exam['name'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      className: json['className'] as String? ?? '',
      sectionName: json['sectionName'] as String? ?? '',
      rollNo: json['rollNo'] as String? ?? '',
      symbolNo: json['symbolNo'] as String?,
      overallGrade: summary == null ? null : gradeFor(summary.percent, bands),
      summary: summary,
      totalStudents: json['totalStudents'] as int? ?? 0,
      workingDays: json['workingDays'] as int? ?? 0,
      presentDays: json['presentDays'] as int?,
      subjects: isSkills ? const [] : _subjects(json, bands),
      skills: isSkills ? _skills(json) : const [],
      weightedParts: _weighted(json['weighted'] as Map?),
      // As on the portal's card, a skills report has no overall percentage, grade or division.
      showPercent: !isSkills && shows('showPercentage'),
      showGpa: shows('showGpa'),
      showGrade: !isSkills && shows('showGrade'),
      showResult: shows('showResult'),
      showDivision: !isSkills && shows('showDivision'),
    );
  }

  static List<SubjectResult> _subjects(Map json, List<GradeBand> bands) {
    final marks = {for (final m in _maps(json['marks'])) m['examSubjectId']: m};
    // A combined final can have no papers of its own; listing its subjects as zero would be wrong.
    if (marks.isEmpty) return const [];
    return _maps(json['subjects']).map((s) {
      final m = marks[s['id']];
      final full = _num(s['fullMarks']), pass = _num(s['passMarks']);
      final absent = m?['isAbsent'] as bool? ?? false;
      final total = absent ? 0.0 : _num(m?['totalMarks']);
      return SubjectResult(
        subject: s['subjectName'] as String? ?? '',
        fullMarks: full,
        passMarks: pass,
        total: total,
        theory: _numOrNull(m?['theoryMarks']),
        practical: s['hasPractical'] == true ? _numOrNull(m?['practicalMarks']) : null,
        isAbsent: absent,
        isFail: absent || total < pass,
        grade: gradeFor(full > 0 ? total / full * 100 : 0, bands),
      );
    }).toList();
  }

  static List<SkillSubject> _skills(Map json) {
    final marks = {for (final m in _maps(json['indicatorMarks'])) m['learningIndicatorId']: m};
    final levels = {for (final l in _maps(json['achievementLevels'])) l['id']: l['label'] as String? ?? ''};
    final names = {for (final s in _maps(json['subjects'])) s['id']: s['subjectName'] as String? ?? ''};

    String value(Map indicator) {
      final m = marks[indicator['id']];
      final level = levels[m?['achievementLevelId']];
      if (level != null && level.isNotEmpty) return level;
      final got = _numOrNull(m?['marks']);
      if (got == null) return '-';
      final full = _numOrNull(indicator['fullMarks']);
      return full == null || full == 0 ? formatMarks(got) : '${formatMarks(got)} / ${formatMarks(full)}';
    }

    return _maps(json['competencies'])
        .map((c) => SkillSubject(
              names[c['examSubjectId']] ?? '',
              _maps(c['areas'])
                  .map((a) => SkillArea(
                        a['name'] as String? ?? '',
                        _maps(a['indicators']).map((i) => SkillResult(i['name'] as String? ?? '', value(i))).toList(),
                      ))
                  .toList(),
            ))
        .toList();
  }

  static List<WeightedPart> _weighted(Map? json) {
    if (json == null) return const [];
    final own = _num(json['ownWeight']);
    return [
      for (final c in _maps(json['components']))
        WeightedPart((c['displayName'] ?? c['sourceExamName']) as String? ?? '', _num(c['weight']), _num(c['percent'])),
      if (own > 0) WeightedPart(null, own, _num(json['ownPercent'])),
    ];
  }
}
