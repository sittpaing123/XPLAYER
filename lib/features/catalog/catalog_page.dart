import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/glass.dart';
import '../../data/models.dart';

/// Shared grid screen used by Movies, Series and Live.
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key, required this.title, required this.items, required this.cats, required this.onTap, required this.a, required this.b});
  final String title;
  final FutureProvider<List<Item>> items;
  final FutureProvider<List<Cat>> cats;
  final void Function(BuildContext, Item) onTap;
  final Color a, b;
  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  String _cat = '';
  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(widget.cats).valueOrNull ?? <Cat>[];
    final items = ref.watch(widget.items);
    return Stack(children: [
      GlowBackdrop(a: widget.a, b: widget.b),
      Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kTopBar),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 12), child: Text(widget.title, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800))),
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 24), children: [
              GlassChip(label: 'All', selected: _cat.isEmpty, onTap: () => setState(() => _cat = '')),
              for (final c in cats.take(30)) Padding(padding: const EdgeInsets.only(left: 10), child: GlassChip(label: c.name, selected: _cat == c.id, onTap: () => setState(() => _cat = c.id))),
            ]),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load ${widget.title.toLowerCase()}.\n$e', textAlign: TextAlign.center))),
              data: (all) {
                final list = _cat.isEmpty ? all : all.where((i) => i.cat == _cat).toList();
                if (list.isEmpty) return const Center(child: Text('Nothing in this category.'));
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: .72),
                  itemCount: list.length,
                  itemBuilder: (_, n) => ArtCard(title: list[n].name, imageUrl: list[n].icon, onTap: () => widget.onTap(context, list[n])),
                );
              },
            ),
          ),
        ]),
      ),
    ]);
  }
}
