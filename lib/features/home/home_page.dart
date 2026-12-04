import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/glass.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../player/player_page.dart';
import '../series/series_detail.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiProvider);
    final movies = ref.watch(vodProvider).valueOrNull ?? <Item>[];
    final series = ref.watch(seriesProvider).valueOrNull ?? <Item>[];
    final hero = movies.isEmpty ? null : movies.first;
    void playMovie(Item m) => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(title: m.name, url: api.movieUrl(m.id, m.ext))));
    final upNext = <(Item, bool)>[...series.take(8).map((s) => (s, true)), ...movies.skip(1).take(8).map((m) => (m, false))];

    return Stack(children: [
      const GlowBackdrop(a: Color(0xFFFF6A3D), b: Color(0xFF3355FF)),
      ListView(padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + kTopBar + 220, 0, 40), children: [
        if (hero == null && movies.isEmpty && ref.watch(vodProvider).isLoading)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else if (hero != null) ...[
          const Text('Featured film', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Padding(padding: const EdgeInsets.only(right: 24), child: Text(hero.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, height: 1.05))),
          if (hero.rating.isNotEmpty && hero.rating != 'null') Padding(padding: const EdgeInsets.only(top: 8), child: Text('Rating ${hero.rating}', style: const TextStyle(color: Colors.white70))),
          const SizedBox(height: 20),
          Row(children: [WhitePill(label: 'Play', onTap: () => playMovie(hero)), const SizedBox(width: 12), const GlassCircle(icon: Icons.add_rounded, size: 56)]),
        ],
        const SizedBox(height: 32),
        const Text('Up next', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: upNext.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, n) {
              final (it, isSeries) = upNext[n];
              return SizedBox(
                width: 250,
                child: ArtCard(
                  title: it.name, imageUrl: it.icon,
                  onTap: () => isSeries ? Navigator.push(context, MaterialPageRoute(builder: (_) => SeriesDetailPage(series: it))) : playMovie(it),
                ),
              );
            },
          ),
        ),
      ]),
    ]);
  }
}
