import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/network/api_client.dart';
import '../../core/network/providers.dart';
import '../../features/home/application/home_providers.dart';
import '../data/class_list.dart';
import '../data/given_homework.dart';
import '../data/online.dart';
import 'out_item.dart';

/// Attendance and homework on their way to the server. Everything goes through here, with or without
/// internet: it is saved on the phone first and removed once the server has it, so nothing is lost if
/// the app is closed halfway. It is kept encrypted, and stays on the phone when the teacher signs out.
final outboxProvider = StateNotifierProvider<Outbox, List<OutItem>>((ref) => Outbox(
      ref.watch(apiClientProvider),
      ref.watch(sessionUserIdProvider),
      ref.watch(onlineProvider.notifier),
      onSent: (item) {
        if (item.kind == OutKind.attendance) {
          ref.invalidate(classListProvider);
        } else {
          ref.invalidate(givenHomeworkProvider);
        }
      },
    ));

/// The attendance of one class on one day that the server doesn't have yet.
final waitingAttendanceProvider = Provider.family<OutItem?, ClassDay>((ref, day) => ref
    .watch(outboxProvider)
    .where((i) => i.kind == OutKind.attendance && i.room == day.room && i.day == day.day)
    .lastOrNull);

/// A random id in the form the server uses (UUID version 4).
String newId() {
  final random = Random.secure();
  final b = [for (var i = 0; i < 16; i++) random.nextInt(256)];
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class Outbox extends StateNotifier<List<OutItem>> {
  Outbox(this._api, this._userId, this._online, {required this.onSent}) : super(const []) {
    _ready = _open();
    unawaited(sendAll());
  }

  final ApiClient _api;
  final String? _userId;
  final StateController<bool> _online;
  final void Function(OutItem item) onSent;
  late final Future<void> _ready;

  /// Items are sent one at a time, in turn.
  Future<void> _turn = Future.value();
  Future<void>? _sendingAll;

  /// How long a page waits for an answer before it lets the teacher go on.
  static const patience = Duration(seconds: 8);

  static const _storage = FlutterSecureStorage();
  static String _key(String userId) => 'staff_outbox_$userId';

  Future<void> _open() async {
    final userId = _userId;
    if (userId == null) return;
    final raw = await _storage.read(key: _key(userId));
    if (raw == null || !mounted) return;
    try {
      state = [for (final i in jsonDecode(raw) as List) OutItem.fromJson(i as Map)];
    } catch (_) {
      return; // Written by a version of the app this one can't read.
    }
  }

  Future<void> _set(List<OutItem> items) async {
    final userId = _userId;
    if (!mounted || userId == null) return;
    state = items;
    await _storage.write(key: _key(userId), value: jsonEncode(items));
  }

  OutItem? find(String id) => mounted ? state.where((i) => i.id == id).firstOrNull : null;

  Future<void> _replace(OutItem item) => _set([for (final i in state) i.id == item.id ? item : i]);

  Future<void> remove(String id) => _set(state.where((i) => i.id != id).toList());

  /// Saves [item] on the phone and tries to send it. The answer is what became of it: null when the
  /// server has it, else the item as it is now.
  Future<OutItem?> save(OutItem item) async {
    await _ready;
    if (!mounted) return item;
    // Correcting attendance that wasn't sent yet replaces it. One being sent right now is left to finish.
    bool isOlder(OutItem i) =>
        i.id == item.id ||
        item.kind == OutKind.attendance &&
            i.kind == item.kind &&
            i.room == item.room &&
            i.day == item.day &&
            i.state != OutState.sending;
    await _set([...state.where((i) => !isOlder(i)), item]);
    final wasOnline = _online.state;
    final sent = _inTurn(() => _send(item.id));
    // Known to be offline: still tried, but nobody waits for it.
    if (wasOnline) await sent.timeout(patience, onTimeout: () => false);
    return find(item.id);
  }

  /// Sends everything that is waiting, oldest first. Safe to call at any time.
  Future<void> sendAll() => _sendingAll ??= _inTurn(() async {
        await _ready;
        if (!mounted) return;
        for (final id in [for (final i in state) if (i.state == OutState.waiting) i.id]) {
          if (!await _send(id)) break;
        }
      }).whenComplete(() => _sendingAll = null);

  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _turn.then((_) => work());
    _turn = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// False when the server couldn't be asked, so trying the next one makes no sense.
  Future<bool> _send(String id) async {
    final item = find(id);
    if (item == null || item.state != OutState.waiting) return true;
    await _replace(item.copyWith(state: OutState.sending));
    final result = await _api.post<Object?>(item.path, body: item.request, fromData: (d) => d);
    // Signed out meanwhile. The saved copy still says "waiting", and sending it again does no harm.
    if (!mounted) return false;
    noteAnswer(_online, result);

    if (result.ok) {
      final savedAt = (result.data as Map?)?['savedAtUtc'];
      await _set([
        for (final i in state)
          if (i.id != id)
            // A correction made while this one was on its way was based on this one.
            item.kind == OutKind.attendance && i.kind == item.kind && i.room == item.room && i.day == item.day
                ? i.copyWith(body: {...i.body, 'lastSeenAtUtc': savedAt})
                : i,
      ]);
      onSent(item);
      return true;
    }

    final status = result.statusCode;
    if (result.isUnreachable || status == 401 || status == 408 || status == 429) {
      await _replace(item.copyWith(state: OutState.waiting, savedOnPhoneAt: item.savedOnPhoneAt ?? item.madeAt));
      return false;
    }
    final changed = item.kind == OutKind.attendance && result.code == 'changed';
    await _replace(item.copyWith(
      state: changed ? OutState.changed : OutState.refused,
      theirs: changed ? result.details : null,
      problem: result.error,
      problemCode: result.code,
    ));
    return true;
  }

  /// The teacher has chosen between their own marks and the other teacher's.
  Future<OutItem?> resolve(OutItem item, Map<String, Mark> marks) => save(item.copyWith(
        state: OutState.waiting,
        body: {
          ...item.body,
          'lastSeenAtUtc': item.theirs?['savedAtUtc'],
          'records': [
            for (final r in item.body['records'] as List)
              {...r as Map, 'status': (marks[r['userId']] ?? Mark.of(r['status'])!).index},
          ],
        },
      ));

  /// Homework whose hand-in date passed while it waited.
  Future<OutItem?> setDueDate(OutItem item, String apiDate) =>
      save(item.copyWith(state: OutState.waiting, body: {...item.body, 'dueDate': apiDate}));
}
