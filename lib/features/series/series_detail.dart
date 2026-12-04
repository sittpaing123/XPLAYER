import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/glass.dart';
import '../../data/library.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../player/player_page.dart';

class SeriesDetailPage extends ConsumerStatefulWidget {
  const SeriesDetailPage({super.key, required this.series});
  final Item series;
  @override
  ConsumerState<SeriesDetailPage> createState() => _SeriesDetailPageState();
}

class _SeriesDetailPageState extends ConsumerState<SeriesDetailPage> {
  int? _season;
  @override
  Widget build(BuildContext context) {
    final eps = ref.watch(episodesProvider(widget.series.id));
    final api = ref.watch(apiProvider);
    return Scaffold(
      body: Stack(children: [
        const GlowBackdrop(a: Color(0xFFFF3D6E), b: Color(0xFF2B8CFF)),
        SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                GlassCircle(icon: Icons.chevron_left_rounded, size: 58, onTap: () => Navigator.pop(context)),
                const GlassCircle(icon: Icons.cast_rounded, size: 58), // TODO: Chromecast / AirPlay
              ]),
            ),
            const Spacer(),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Text(widget.series.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, height: 1.05))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Glass(
                radius: 32,
                opacity: .1,
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * .5,
                  child: eps.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Could not load episodes.\n$e', textAlign: TextAlign.center)),
                    data: (map) {
                      if (map.isEmpty) return const Center(child: Text('No episodes available.'));
                      final seasons = map.keys.toList()..sort();
                      final cur = _season ?? seasons.first;
                      final list = map[cur] ?? [];
                      return Column(children: [
                        SizedBox(height: 46, child: ListView(scrollDirection: Axis.horizontal, children: [
                          for (final s in seasons) Padding(padding: const EdgeInsets.only(right: 10), child: GlassChip(label: 'Season $s', selected: s == cur, onTap: () => setState(() => _season = s))),
                        ])),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (_, n) {
                              final e = list[n];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${e.num}. ${e.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                                subtitle: Text(e.duration.isEmpty || e.duration == 'null' ? 'Season ${e.season}' : e.duration, style: const TextStyle(color: Colors.white60)),
                                trailing: const Icon(Icons.download_rounded, color: Colors.white70), // TODO: downloads
                                onTap: () {
                                  ref.read(libraryProvider.notifier).addHistory('series', widget.series);
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(title: '${widget.series.name} · S${e.season}:E${e.num}', url: api.episodeUrl(e))));
                                },
                              );
                            },
                          ),
                        ),
                      ]);
                    },
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
