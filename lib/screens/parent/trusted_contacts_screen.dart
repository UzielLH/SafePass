import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../state/contacts_state.dart';
import '../../widgets/contact_card.dart';
import '../../widgets/parent_bottom_nav.dart';
import '../../widgets/sp_loader.dart';
import '../../widgets/sp_top_bar.dart';

class TrustedContactsScreen extends StatefulWidget {
  const TrustedContactsScreen({super.key});

  @override
  State<TrustedContactsScreen> createState() => _TrustedContactsScreenState();
}

class _TrustedContactsScreenState extends State<TrustedContactsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ContactsState>().load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ContactsState>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: SPTopBar(
        title: 'Contactos de confianza',
        showBack: true,
        onBack: () => context.go('/parent/home'),
        actions: [
          IconButton(
            onPressed: () => context.push('/parent/contacts/new'),
            icon: const Icon(Icons.add, color: AppColors.primaryDark),
            tooltip: 'Agregar contacto',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (q) => context.read<ContactsState>().setQuery(q),
              decoration: InputDecoration(
                hintText: 'Buscar contactos...',
                prefixIcon: const Icon(Icons.search, color: AppColors.neutralGray2),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Limpiar',
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<ContactsState>().setQuery('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: state.isLoading && state.items.isEmpty
                ? const SPLoader()
                : state.error != null
                    ? SPErrorState(
                        message: state.error!,
                        onRetry: () => context.read<ContactsState>().load(force: true),
                      )
                    : state.items.isEmpty
                        ? SPEmptyState(
                            icon: Icons.people_alt_outlined,
                            title: state.query.isEmpty
                                ? 'Sin contactos aún'
                                : 'Sin resultados',
                            subtitle: state.query.isEmpty
                                ? 'Agrega a las personas que pueden recoger a tus hijos.'
                                : 'Intenta con otro término de búsqueda.',
                          )
                        : RefreshIndicator(
                            color: AppColors.primaryDark,
                            onRefresh: () => context.read<ContactsState>().load(force: true),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xxxl,
                              ),
                              itemCount: state.items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (_, i) {
                                final c = state.items[i];
                                return ContactCard(
                                  contact: c,
                                  onTap: () => context.push('/parent/contacts/${c.id}'),
                                  onEdit: () => context.push('/parent/contacts/${c.id}'),
                                  onDelete: () async {
                                    final ok = await context.read<ContactsState>().delete(c.id);
                                    if (!ok && mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('No pudimos eliminar el contacto.')),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        onPressed: () => context.push('/parent/contacts/new'),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const ParentBottomNav(activeIndex: 3),
    );
  }
}
