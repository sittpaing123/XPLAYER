import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/glass.dart';
import '../../data/library.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../player/open.dart';

Future<void> signOut(WidgetRef ref) async {
  (await SharedPreferences.getInstance()).clear();
  ref.read(libraryProvider.notifier).reset();
  ref.read(accountProvider.notifier).state = null;
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Widget _section(BuildContext context, WidgetRef ref, String title, List<Entry> list) {
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 28, bottom: 14), child: Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
      SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, n) => SizedBox(
            width: 250,
            child: ArtCard(title: list[n].item.name, imageUrl: list[n].item.icon, onTap: () => openItem(context, ref, list[n].kind, list[n].item)),
          ),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vod = ref.watch(vodProvider);
    final movies = vod.valueOrNull ?? <Item>[];
    final series = ref.watch(seriesProvider).valueOrNull ?? <Item>[];
    final lib = ref.watch(libraryProvider);
    final hero = movies.isEmpty ? null : movies.first;
    final isFav = hero != null && lib.favs.any((e) => e.key == 'vod:${hero.id}');
    final upNext = [...series.take(8).map((s) => Entry('series', s)), ...movies.skip(1).take(8).map((m) => Entry('vod', m))];

    return Stack(children: [
      const GlowBackdrop(a: Color(0xFFFF6A3D), b: Color(0xFF3355FF)),
      ListView(padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + kTopBar + 200, 0, 40), children: [
        if (hero == null && vod.isLoading)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else if (hero != null) ...[
          const Text('Featured film', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Padding(padding: const EdgeInsets.only(right: 24), child: Text(hero.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, height: 1.05))),
          if (hero.rating.isNotEmpty && hero.rating != 'null') Padding(padding: const EdgeInsets.only(top: 8), child: Text('Rating ${hero.rating}', style: const TextStyle(color: Colors.white70))),
          const SizedBox(height: 20),
          Row(children: [
            WhitePill(label: 'Play', onTap: () => openItem(context, ref, 'vod', hero)),
            const SizedBox(width: 12),
            GlassCircle(icon: isFav ? Icons.check_rounded : Icons.add_rounded, size: 56, onTap: () => ref.read(libraryProvider.notifier).toggleFav('vod', hero)),
          ]),
        ],
        _section(context, ref, 'Recently watched', lib.history),
        _section(context, ref, 'Favourites', lib.favs),
        _section(context, ref, 'Up next', upNext),
        Padding(
          padding: const EdgeInsets.only(top: 36),
          child: Align(alignment: Alignment.centerLeft, child: GlassChip(label: 'Change source', selected: false, onTap: () => signOut(ref))),
        ),
      ]),
    ]);
  }
}
