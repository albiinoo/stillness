import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/models/anon_user.dart';
import '../../../core/storage/local_store.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepository(ref.watch(localStoreProvider));
});

class OnboardingRepository {
  OnboardingRepository(this._store);

  final LocalStore _store;
  final _random = Random();
  final _uuid = const Uuid();

  static const List<String> availableTopics = [
    'Kuliah',
    'Overthinking',
    'Lelah',
    'Harapan',
  ];

  static const List<String> _prefixes = [
    'Awan Tenang',
    'Embun Pagi',
    'Langit Teduh',
    'Riak Biru',
    'Angin Sore',
    'Daun Hujan',
    'Bintang Pelan',
  ];

  String generateAlias() {
    final prefix = _prefixes[_random.nextInt(_prefixes.length)];
    final number = (_random.nextInt(89) + 10).toString();
    return '$prefix #$number';
  }

  AnonUser? getSavedUser() => _store.loadAnonUser();

  Future<AnonUser> createAndSaveAnonUser({
    required String aliasName,
    required int avatarIndex,
    required List<String> favoriteTopics,
    required bool contentWarningEnabled,
  }) async {
    final user = AnonUser(
      id: _uuid.v4(),
      aliasName: aliasName,
      avatarIndex: avatarIndex,
      favoriteTopics: favoriteTopics.isEmpty
          ? List<String>.from(availableTopics)
          : favoriteTopics,
      contentWarningEnabled: contentWarningEnabled,
      acceptedDisclaimerAt: DateTime.now(),
    );
    await _store.saveAnonUser(user);
    return user;
  }
}
