import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'brand.dart';

/// Whether Nepali is offered. The app reads the setting only through here, so taking it from the
/// backend later means changing this one provider.
final nepaliLanguageEnabledProvider = Provider<bool>((ref) => Brand.nepaliLanguage);
