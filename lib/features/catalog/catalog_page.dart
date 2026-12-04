import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/glass.dart';
import '../../data/library.dart';
import '../../data/models.dart';
import '../player/open.dart';

/// Shared grid for Movies and Series. Long-press a card to favourite it.
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key, required this.title, required this.kind, required this.items, required this.cats, required this.a, required this.b});
  final String title, kind; // kind: 'vod' | 'series'
  final FutureProvider<List<Item>> items;
  final FutureProvider<List<Cat>> cats;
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
    final favs = ref.watch(libraryProvider).favs;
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
                if (list.isEmpty) return const Center(child: Text('Nothing here yet.'));
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: .72),
                  itemCount: list.length,
                  itemBuilder: (_, n) {
                    final it = list[n];
                    return ArtCard(
                      title: it.name,
                      imageUrl: it.icon,
                      favorite: favs.any((e) => e.key == '${widget.kind}:${it.id}'),
                      onTap: () => openItem(context, ref, widget.kind, it),
                      onLongPress: () => ref.read(libraryProvider.notifier).toggleFav(widget.kind, it),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    ]);
  }
}
