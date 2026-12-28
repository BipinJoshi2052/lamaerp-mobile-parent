import '../../core/dates/app_dates.dart';
import '../data/class_list.dart';

enum OutKind { attendance, homework }

/// [changed]: someone else took this attendance meanwhile, so the teacher has to choose.
/// [refused]: the server said no, and sending it again won't help.
enum OutState { waiting, sending, changed, refused }

/// Work saved on the phone until the server has it.
class OutItem {
  final String id;
  final OutKind kind;
  final String room, roomName;
  final DateTime madeAt;

  /// Set once it is known that it couldn't be sent straight away. The server then applies the rules for
  /// late attendance.
  final DateTime? savedOnPhoneAt;
  final OutState state;

  /// What is sent, without what this class adds in [request].
  final Map<String, dynamic> body;

  /// Students' names by user id, to show an attendance without internet.
  final Map<String, String> names;
  final String? problem, problemCode;

  /// For [OutState.changed]: savedAtUtc, takenBy and records from the server.
  final Map? theirs;

  const OutItem({
    required this.id,
    required this.kind,
    required this.room,
    required this.roomName,
    required this.madeAt,
    required this.body,
    this.savedOnPhoneAt,
    this.state = OutState.waiting,
    this.names = const {},
    this.problem,
    this.problemCode,
    this.theirs,
  });

  factory OutItem.attendance({
    required String id,
    required String room,
    required String roomName,
    required DateTime day,
    required List<({ClassStudent student, Mark mark})> marks,
    required String? lastSeenAtUtc,
  }) {
    final [classId, sectionId] = room.split('_');
    return OutItem(
      id: id,
      kind: OutKind.attendance,
      room: room,
      roomName: roomName,
      madeAt: DateTime.now(),
      names: {for (final m in marks) m.student.userId: m.student.name},
      body: {
        'classId': classId,
        'sectionId': sectionId,
        'attendanceDate': AppDates.toApiDate(day),
        'checkForChanges': true,
        'lastSeenAtUtc': lastSeenAtUtc,
        'records': [
          for (final m in marks)
            {
              'studentId': m.student.studentId,
              'userId': m.student.userId,
              'status': m.mark.index,
              'remarks': m.student.remarks,
            },
        ],
      },
    );
  }

  factory OutItem.homework({
    required String id,
    required String room,
    required String roomName,
    required String subjectId,
    required String title,
    required String description,
    required DateTime dueDate,
  }) {
    final [classId, sectionId] = room.split('_');
    return OutItem(
      id: id,
      kind: OutKind.homework,
      room: room,
      roomName: roomName,
      madeAt: DateTime.now(),
      body: {
        // The server saves one id once, so sending it twice is safe.
        'id': id,
        'title': title,
        'description': description.isEmpty ? null : description,
        'classId': classId,
        'sectionId': sectionId,
        'subjectId': subjectId,
        'dueDate': AppDates.toApiDate(dueDate),
      },
    );
  }

  bool get isWaiting => state == OutState.waiting || state == OutState.sending;

  /// "2026-12-27" for attendance.
  String get day => (body['attendanceDate'] as String? ?? '').split('T').first;

  Map<String, Mark> get marks => _marks(body['records']);
  Map<String, Mark> get theirMarks => _marks(theirs?['records']);

  static Map<String, Mark> _marks(Object? records) => {
        for (final r in (records as List?) ?? const [])
          if (Mark.of((r as Map)['status']) case final mark?) r['userId'] as String: mark,
      };

  String get path => kind == OutKind.attendance ? '/api/attendance' : '/api/homework';

  Map<String, dynamic> get request => {
        ...body,
        if (kind == OutKind.attendance) 'savedOnPhoneAtUtc': savedOnPhoneAt?.toUtc().toIso8601String(),
      };

  OutItem copyWith({
    OutState? state,
    DateTime? savedOnPhoneAt,
    Map<String, dynamic>? body,
    String? problem,
    String? problemCode,
    Map? theirs,
  }) =>
      OutItem(
        id: id,
        kind: kind,
        room: room,
        roomName: roomName,
        madeAt: madeAt,
        names: names,
        body: body ?? this.body,
        savedOnPhoneAt: savedOnPhoneAt ?? this.savedOnPhoneAt,
        state: state ?? this.state,
        // These belong to the last answer, so they don't outlive it.
        problem: problem,
        problemCode: problemCode,
        theirs: theirs,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'room': room,
        'roomName': roomName,
        'madeAt': madeAt.toIso8601String(),
        'savedOnPhoneAt': savedOnPhoneAt?.toIso8601String(),
        'state': (state == OutState.sending ? OutState.waiting : state).name,
        'body': body,
        'names': names,
        'problem': problem,
        'problemCode': problemCode,
        'theirs': theirs,
      };

  factory OutItem.fromJson(Map json) {
    final madeAt = DateTime.parse(json['madeAt'] as String);
    final saved = json['savedOnPhoneAt'] as String?;
    return OutItem(
      id: json['id'] as String,
      kind: OutKind.values.byName(json['kind'] as String),
      room: json['room'] as String,
      roomName: json['roomName'] as String,
      madeAt: madeAt,
      // It outlived the app being closed, so it wasn't sent when it was made.
      savedOnPhoneAt: saved == null ? madeAt : DateTime.parse(saved),
      state: OutState.values.byName(json['state'] as String),
      body: (json['body'] as Map).cast<String, dynamic>(),
      names: (json['names'] as Map).cast<String, String>(),
      problem: json['problem'] as String?,
      problemCode: json['problemCode'] as String?,
      theirs: json['theirs'] as Map?,
    );
  }
}
