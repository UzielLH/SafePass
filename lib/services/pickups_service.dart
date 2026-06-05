import '../core/config/env.dart';
import '../models/pickup_event.dart';
import 'api_client.dart';
import 'mock_data.dart';

enum HistoryFilter { all, mine, delegated, expired }

extension HistoryFilterX on HistoryFilter {
  String get label => switch (this) {
        HistoryFilter.all => 'Todos',
        HistoryFilter.mine => 'Por mí',
        HistoryFilter.delegated => 'Delegados',
        HistoryFilter.expired => 'Expirados',
      };
}

class PickupsService {
  PickupsService._();
  static final PickupsService instance = PickupsService._();

  Future<List<PickupEvent>> history({HistoryFilter filter = HistoryFilter.all}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      final all = List<PickupEvent>.from(MockData.history)
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return switch (filter) {
        HistoryFilter.all => all,
        HistoryFilter.mine => all.where((e) => e.outcome == PickupOutcome.success).toList(),
        HistoryFilter.delegated => all.where((e) => e.outcome == PickupOutcome.delegated).toList(),
        HistoryFilter.expired => all.where((e) => e.outcome == PickupOutcome.expired).toList(),
      };
    }
    return ApiClient.instance.get(
      '/pickups',
      query: {'filter': filter.name},
      parser: (data) =>
          (data as List).map((e) => PickupEvent.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<PickupEvent>> forChild(String childId) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      return MockData.history.where((e) => e.childId == childId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
    return ApiClient.instance.get(
      '/children/$childId/pickups',
      parser: (data) =>
          (data as List).map((e) => PickupEvent.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
