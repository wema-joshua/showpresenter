import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod 3.0 moved `StateProvider` behind `package:flutter_riverpod/
/// legacy.dart` to discourage its use in favor of the `Notifier` API. This
/// tiny helper gives the same one-line ergonomics as `StateProvider` while
/// using the modern, non-legacy `NotifierProvider` underneath — so every
/// call site's `ref.read(provider.notifier).state = value` keeps working
/// completely unchanged.
class _ValueNotifier<T> extends Notifier<T> {
  final T Function() _initial;
  _ValueNotifier(this._initial);

  @override
  T build() => _initial();
}

NotifierProvider<_ValueNotifier<T>, T> valueProvider<T>(T Function() initial) {
  return NotifierProvider<_ValueNotifier<T>, T>(() => _ValueNotifier<T>(initial));
}
