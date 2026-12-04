import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/glass.dart';
import '../../data/epg.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/library.dart';
import '../player/open.dart';

/// Live TV with EPG: now / next, progress bar, and a schedule sheet per channel.
class LiveGuidePage extends ConsumerStatefulWidget {
  const LiveGuidePage({super.key});
  @override
  ConsumerState<LiveGuidePage> createState() => _LiveGuidePageState();
}

class _LiveGuidePageState extends ConsumerState<LiveGuidePage> {
  String _cat = '';

  List<Program> _programs(Map<String, List<Program>>? epg, Item ch) =>
      ch.epgId.isEmpty || ch.epgId == 'null' ? const [] : (epg?[ch.epgId.toLowerCase()] ?? const []);

  void _schedule(Item ch, List<Program> progs) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        maxChildSize: .92,
        builder: (_, sc) => Glass(
          radius: 32,
          opacity: .2,
          child: ListView(controller: sc, padding: const EdgeInsets.all(20), children: [
            Text(ch.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (progs.isEmpty) const Text('No schedule for this channel.', style: TextStyle(color: Colors.white70)),
            for (final p in progs.where((p) => p.stop.isAfter(DateTime.now())))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 92, child: Text('${hm(p.start)}–${hm(p.stop)}', style: const TextStyle(color: Colors.white70))),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (p.desc.isNotEmpty) Text(p.desc, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(liveCatsProvider).valueOrNull ?? <Cat>[];
    final chans = ref.watch(liveProvider);
    final epg = ref.watch(epgProvider);
    final now = DateTime.now();
    final favs = ref.watch(libraryProvider).favs;
    return Stack(children: [
      const GlowBackdrop(a: Color(0xFFFFB84D), b: Color(0xFF7B3DFF)),
      Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + kTopBar),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Live', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800)),
              const SizedBox(width: 14),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(epg.isLoading ? 'Loading guide…' : epg.hasError ? 'Guide unavailable' : '', style: const TextStyle(color: Colors.white60)),
              ),
              const Spacer(),
              if (epg.hasError) GestureDetector(onTap: () => ref.invalidate(epgProvider), child: const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Retry', style: TextStyle(fontWeight: FontWeight.w700)))),
            ]),
          ),
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 24), children: [
              GlassChip(label: 'All', selected: _cat.isEmpty, onTap: () => setState(() => _cat = '')),
              for (final c in cats.take(30)) Padding(padding: const EdgeInsets.only(left: 10), child: GlassChip(label: c.name, selected: _cat == c.id, onTap: () => setState(() => _cat = c.id))),
            ]),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: chans.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load channels.\n$e', textAlign: TextAlign.center))),
              data: (all) {
                final list = _cat.isEmpty ? all : all.where((c) => c.cat == _cat).toList();
                if (list.isEmpty) return const Center(child: Text('No channels in this category.'));
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, n) {
                    final ch = list[n];
                    final progs = _programs(epg.valueOrNull, ch);
                    final cur = currentOf(progs, now), nx = nextOf(progs, now);
                    final fav = favs.any((e) => e.key == 'live:${ch.id}');
                    return GestureDetector(
                      onTap: () => openItem(context, ref, 'live', ch),
                      onLongPress: () => ref.read(libraryProvider.notifier).toggleFav('live', ch),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .09), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: .18))),
                        child: Row(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              width: 60, height: 60,
                              child: ch.icon.isEmpty
                                  ? const Icon(Icons.tv_rounded, color: Colors.white54)
                                  : Image.network(ch.icon, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.tv_rounded, color: Colors.white54)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Flexible(child: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                                if (fav) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.favorite_rounded, size: 16)),
                              ]),
                              if (cur != null) ...[
                                const SizedBox(height: 3),
                                Text(cur.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70)),
                                const SizedBox(height: 6),
                                ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: cur.progress(now), minHeight: 3, backgroundColor: Colors.white24, color: Colors.white)),
                              ],
                              if (nx != null) Padding(padding: const EdgeInsets.only(top: 5), child: Text('Next · ${hm(nx.start)}  ${nx.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12))),
                            ]),
                          ),
                          IconButton(icon: const Icon(Icons.schedule_rounded, color: Colors.white70), onPressed: () => _schedule(ch, progs)),
                        ]),
                      ),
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
