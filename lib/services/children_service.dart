import '../core/config/env.dart';
import '../models/child.dart';
import 'api_client.dart';
import 'mock_data.dart';

class ChildrenService {
  ChildrenService._();
  static final ChildrenService instance = ChildrenService._();

  final List<Child> _mockChildren = List.of(MockData.children);

  Future<List<Child>> list() async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      return List.unmodifiable(_mockChildren);
    }
    return ApiClient.instance.get(
      '/children',
      parser: (data) => (data as List).map((e) => Child.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<Child?> getById(String id) async {
    if (Env.useMockData) {
      try {
        return _mockChildren.firstWhere((c) => c.id == id);
      } catch (_) {
        return null;
      }
    }
    return ApiClient.instance.get(
      '/children/$id',
      parser: (data) => data == null ? null : Child.fromJson(data as Map<String, dynamic>),
    );
  }
}
