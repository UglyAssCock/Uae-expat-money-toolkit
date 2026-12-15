import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/storage.dart';
import '../domain/salary.dart';

/// Which tool produced a saved result.
enum ToolKind {
  gratuity,
  salary,
  rent,
  visa,
  costOfLiving,
  budget,
  emergencyFund,
  savingsGoal,
  remittance,
  first30,
  emirateCompare,
  jobOffers,
}

/// A calculation result the user chose to keep. Stored as already-localized
/// text lines so it can be shown and shared offline exactly as calculated.
class SavedCalculation {
  const SavedCalculation({
    required this.id,
    required this.tool,
    required this.title,
    required this.createdAt,
    required this.headline,
    required this.lines,
  });

  final String id;
  final ToolKind tool;
  final String title;
  final DateTime createdAt;
  final String headline;
  final List<String> lines;

  Map<String, Object?> toJson() => {
        'id': id,
        'tool': tool.name,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'headline': headline,
        'lines': lines,
      };

  static SavedCalculation? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      return SavedCalculation(
        id: raw['id'] as String,
        tool: ToolKind.values.firstWhere((t) => t.name == raw['tool']),
        title: raw['title'] as String? ?? '',
        createdAt: DateTime.parse(raw['createdAt'] as String),
        headline: raw['headline'] as String? ?? '',
        lines: (raw['lines'] as List?)?.whereType<String>().toList() ?? const [],
      );
    } catch (_) {
      return null;
    }
  }
}

String newId() {
  final r = math.Random();
  return '${DateTime.now().microsecondsSinceEpoch}${r.nextInt(1 << 20)}';
}

class SavedCalculationsRepository extends ChangeNotifier {
  SavedCalculationsRepository(this._store);
  final KeyValueStore _store;

  static const int maxItems = 200;

  /// Notifies listeners after the underlying store changed externally.
  void refresh() => notifyListeners();

  List<SavedCalculation> get all {
    final raw = _store.getJson(StoreKeys.savedCalculations);
    if (raw is! List) return const [];
    return raw.map(SavedCalculation.fromJson).whereType<SavedCalculation>().toList();
  }

  Future<void> add(SavedCalculation c) async {
    final list = [c, ...all];
    if (list.length > maxItems) list.removeRange(maxItems, list.length);
    await _store.setJson(
        StoreKeys.savedCalculations, list.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> delete(String id) async {
    final list = all.where((e) => e.id != id).toList();
    await _store.setJson(
        StoreKeys.savedCalculations, list.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> clear() async {
    await _store.remove(StoreKeys.savedCalculations);
    notifyListeners();
  }
}

class JobOffersRepository extends ChangeNotifier {
  JobOffersRepository(this._store);
  final KeyValueStore _store;

  void refresh() => notifyListeners();

  List<JobOffer> get all {
    final raw = _store.getJson(StoreKeys.jobOffers);
    if (raw is! List) return const [];
    final out = <JobOffer>[];
    for (final e in raw) {
      if (e is Map) {
        try {
          out.add(JobOffer.fromJson(e.cast<String, Object?>()));
        } catch (_) {}
      }
    }
    return out;
  }

  Future<void> save(JobOffer offer) async {
    final list = all;
    final i = list.indexWhere((o) => o.id == offer.id);
    if (i >= 0) {
      list[i] = offer;
    } else {
      list.add(offer);
    }
    await _store.setJson(StoreKeys.jobOffers, list.map((o) => o.toJson()).toList());
    notifyListeners();
  }

  Future<void> delete(String id) async {
    final list = all.where((o) => o.id != id).toList();
    await _store.setJson(StoreKeys.jobOffers, list.map((o) => o.toJson()).toList());
    notifyListeners();
  }
}

/// Persists simple form values (numbers, flags, choices) for tools whose
/// inputs should survive app restarts (planner, first-30-days checklist).
class FormMemory {
  FormMemory(this._store, this.prefix);
  final KeyValueStore _store;
  final String prefix;

  Map<String, Object?> read() {
    final raw = _store.getJson(prefix);
    return raw is Map ? raw.cast<String, Object?>() : <String, Object?>{};
  }

  Future<void> write(Map<String, Object?> values) => _store.setJson(prefix, values);

  Future<void> clear() => _store.remove(prefix);
}

/// Data-management actions used by Settings.
class DataManager {
  DataManager(this._store);
  final KeyValueStore _store;

  Future<void> resetPlanner() =>
      _store.removeWhere((k) => k.startsWith(StoreKeys.plannerPrefix));

  Future<void> clearAll() => _store.clear();
}
