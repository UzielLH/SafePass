import '../core/config/env.dart';
import '../models/trusted_contact.dart';
import 'api_client.dart';
import 'mock_data.dart';

class ContactsService {
  ContactsService._();
  static final ContactsService instance = ContactsService._();

  final List<TrustedContact> _store = List.of(MockData.contacts);

  Future<List<TrustedContact>> list({String? query}) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final q = query?.trim().toLowerCase();
      if (q == null || q.isEmpty) return List.unmodifiable(_store);
      return _store
          .where((c) =>
              c.fullName.toLowerCase().contains(q) ||
              c.phone.contains(q) ||
              c.relation.label.toLowerCase().contains(q))
          .toList();
    }
    return ApiClient.instance.get(
      '/contacts',
      query: query != null ? {'q': query} : null,
      parser: (data) =>
          (data as List).map((e) => TrustedContact.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<TrustedContact> create(TrustedContact c) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 250));
      final created = c.copyWith();
      _store.add(TrustedContact(
        id: 'tc-${DateTime.now().millisecondsSinceEpoch}',
        fullName: created.fullName,
        phone: created.phone,
        email: created.email,
        relation: created.relation,
        photoUrl: created.photoUrl,
        canPickUpAll: created.canPickUpAll,
        allowedChildIds: created.allowedChildIds,
        notifyOnUse: created.notifyOnUse,
        isEmergencyContact: created.isEmergencyContact,
      ));
      return _store.last;
    }
    return ApiClient.instance.post(
      '/contacts',
      body: c.toJson(),
      parser: (data) => TrustedContact.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<TrustedContact> update(TrustedContact c) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      final i = _store.indexWhere((x) => x.id == c.id);
      if (i != -1) _store[i] = c;
      return c;
    }
    return ApiClient.instance.put(
      '/contacts/${c.id}',
      body: c.toJson(),
      parser: (data) => TrustedContact.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> delete(String id) async {
    if (Env.useMockData) {
      await Future.delayed(const Duration(milliseconds: 150));
      _store.removeWhere((c) => c.id == id);
      return;
    }
    await ApiClient.instance.delete('/contacts/$id');
  }
}
