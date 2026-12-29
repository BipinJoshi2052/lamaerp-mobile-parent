import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'online.dart';

/// What the school lets this person do. The server checks it again on every request, so this only
/// decides which pages are offered.
class MyPermissions {
  final bool isAdmin;
  final Set<String> names;

  MyPermissions.fromJson(Map json)
      : isAdmin = json['isAdmin'] as bool? ?? false,
        names = {for (final p in (json['permissions'] as List?) ?? const []) '$p'};

  bool has(String name) => isAdmin || names.contains(name);
}

final myPermissionsProvider = FutureProvider<Loaded<MyPermissions>>((ref) => loadOrSaved(
      ref,
      key: 'permissions',
      path: '/api/auth/my-permissions',
      parse: (d) => MyPermissions.fromJson(d as Map),
    ));

/// False while it isn't known yet.
final maySeeFleetProvider = Provider<bool>(
  (ref) => ref.watch(myPermissionsProvider).maybeWhen(data: (p) => p.data.has('vehicle.view'), orElse: () => false),
);
