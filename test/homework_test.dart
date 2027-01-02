import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/features/homework/homework_models.dart';

void main() {
  test("reads the teacher's comments however they were saved", () {
    List<String> texts(Object? raw) => [for (final r in TeacherRemark.listFrom(raw)) r.text];

    final saved = TeacherRemark.listFrom(
      '{"comments": [{"date": "2027-01-02", "text": "nice", "teacherName": "Admin"}, {"text": "See me", "date": null, "teacherName": null}]}',
    );
    expect(saved.first.text, 'nice');
    expect(saved.first.teacherName, 'Admin');
    expect(saved.first.date, DateTime(2027, 1, 2));
    expect(saved.last.text, 'See me');
    expect(saved.last.date, isNull);

    expect(texts('{"text": "Good"}'), ['Good']);
    expect(texts('Well done'), ['Well done']);
    expect(texts('10'), ['10']);
    expect(texts('{"comments": []}'), isEmpty);
    expect(texts(''), isEmpty);
    expect(texts(null), isEmpty);
  });
}
