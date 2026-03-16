import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/app_repository.dart';

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._repo) : super(const Locale('en')) {
    _load();
  }

  final AppRepository _repo;

  Future<void> _load() async {
    final code = await _repo.getLanguageCode();
    if (code != null && (code == 'en' || code == 'id')) {
      state = Locale(code);
    }
  }

  Future<void> setLanguage(String code) async {
    state = Locale(code);
    await _repo.setLanguageCode(code);
  }
}

final appRepositoryProvider = Provider<AppRepository>((ref) => AppRepository());

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.watch(appRepositoryProvider));
});
