/// Turns the stream of recognised speech into the caption text.
///
/// Pure Dart (no Flutter), so it can be unit tested. The backend sends each
/// sentence as a series of provisional results followed by one final result,
/// all with the same id. This class keeps one entry per id, so a final result
/// replaces the provisional words instead of being added after them, and it
/// ignores anything that arrives late or twice.
class CaptionBuffer {
  /// Older sentences are dropped once the text passes this many characters.
  final int maxChars;
  final List<_Entry> _entries = [];
  int _lastSeq = 0;

  CaptionBuffer({this.maxChars = 400});

  /// Applies one result. Returns true if the caption text changed.
  ///
  /// [seq] is the backend's running number (0 when unknown).
  bool apply({required String id, required String text, required bool isFinal, int seq = 0}) {
    text = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final at = _entries.indexWhere((e) => e.id == id);

    if (at == -1) {
      if (text.isEmpty) return false;
      // A new sentence cannot be older than one already seen.
      if (seq != 0 && seq < _lastSeq) return false;
      _entries.add(_Entry(id, text, isFinal, seq));
      if (seq > _lastSeq) _lastSeq = seq;
      _trim();
      return true;
    }

    final entry = _entries[at];
    if (entry.isFinal) return false; // duplicate final, or provisional text arriving late
    if (seq != 0 && entry.seq != 0 && seq <= entry.seq) return false; // out of order
    if (seq > _lastSeq) _lastSeq = seq;

    if (text.isEmpty) {
      // The recogniser took the words back (it heard noise).
      _entries.removeAt(at);
      return true;
    }
    if (entry.text == text && entry.isFinal == isFinal) return false;
    entry
      ..text = text
      ..isFinal = isFinal
      ..seq = seq;
    return true;
  }

  bool get _openSentence => _entries.isNotEmpty && !_entries.last.isFinal;

  /// Confirmed text. A sentence whose final result never came is treated as
  /// confirmed once later speech has started.
  String get confirmed {
    final done = _openSentence ? _entries.sublist(0, _entries.length - 1) : _entries;
    return done.map((e) => e.text).join(' ');
  }

  /// The sentence still being spoken, or ''.
  String get interim => _openSentence ? _entries.last.text : '';

  bool get isEmpty => _entries.isEmpty;

  /// Drops the half-heard sentence (listening stopped or paused).
  bool clearInterim() {
    if (!_openSentence) return false;
    _entries.removeLast();
    return true;
  }

  void clear() => _entries.clear();

  void _trim() {
    int size() => _entries.fold(0, (n, e) => n + e.text.length + 1);
    while (_entries.length > 1 && size() > maxChars) {
      _entries.removeAt(0);
    }
  }
}

class _Entry {
  final String id;
  String text;
  bool isFinal;
  int seq;
  _Entry(this.id, this.text, this.isFinal, this.seq);
}

/// The first word to show so that the newest words fit in the allowed lines.
///
/// [fits] says whether showing words from `start` to the end fits; showing
/// fewer words fits more easily, so this is a binary search. The last word is
/// always shown, even if it alone is too wide.
int firstVisibleWord(int wordCount, bool Function(int start) fits) {
  if (wordCount <= 1 || fits(0)) return 0;
  var lo = 0, hi = wordCount - 1; // fits(lo) is false
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (fits(mid)) {
      hi = mid;
    } else {
      lo = mid + 1;
    }
  }
  return lo;
}
