import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/glass.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../player/open.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _c = TextEditingController();
  String _q = '';
  List<String> _recents = [];

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _recents = p.getStringList('recents') ?? []);
    });
  }

  Future<void> _remember(String q) async {
    q = q.trim();
    if (q.length < 2) return;
    _recents = [q, ..._recents.where((r) => r != q)].take(8).toList();
    (await SharedPreferences.getInstance()).setStringList('recents', _recents);
  }

  Future<void> _clearRecents() async {
    (await SharedPreferences.getInstance()).remove('recents');
    setState(() => _recents = []);
  }

  @override
  Widget build(BuildContext context) {
    final lists = {
      'live': ref.watch(liveProvider).valueOrNull ?? <Item>[],
      'vod': ref.watch(vodProvider).valueOrNull ?? <Item>[],
      'series': ref.watch(seriesProvider).valueOrNull ?? <Item>[],
    };
    final q = _q.trim().toLowerCase();
    final hits = <(String, Item)>[];
    if (q.length >= 2) {
      for (final e in lists.entries) {
        for (final i in e.value) {
          if (i.name.toLowerCase().contains(q)) hits.add((e.key, i));
          if (hits.length >= 150) break;
        }
      }
    }
    const label = {'live': 'Live', 'vod': 'Movie', 'series': 'Series'};

    return Scaffold(
      body: Stack(children: [
        const GlowBackdrop(a: Color(0xFFFF6A3D), b: Color(0xFF3355FF)),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                GlassCircle(icon: Icons.chevron_left_rounded, size: 58, onTap: () => Navigator.pop(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: Glass(
                    radius: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _c,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (v) => setState(() => _q = v),
                      onSubmitted: _remember,
                      decoration: const InputDecoration(hintText: 'Search channels, movies, series', border: InputBorder.none),
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: q.length < 2
                  ? ListView(padding: const EdgeInsets.all(24), children: [
                      if (_recents.isNotEmpty) ...[
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          const Text('Recent searches', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                          GestureDetector(onTap: _clearRecents, child: const Text('Clear', style: TextStyle(color: Colors.white70))),
                        ]),
                        const SizedBox(height: 14),
                        Wrap(spacing: 10, runSpacing: 10, children: [
                          for (final r in _recents) GlassChip(label: r, selected: false, onTap: () { _c.text = r; setState(() => _q = r); }),
                        ]),
                      ] else
                        const Text('Type at least 2 letters.', style: TextStyle(color: Colors.white60)),
                    ])
                  : hits.isEmpty
                      ? const Center(child: Text('No results.'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                          itemCount: hits.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, n) {
                            final (kind, it) = hits[n];
                            return GestureDetector(
                              onTap: () { _remember(_q); openItem(context, ref, kind, it); },
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .09), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withValues(alpha: .18))),
                                child: Row(children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: SizedBox(width: 52, height: 52, child: it.icon.isEmpty ? const Icon(Icons.movie_rounded, color: Colors.white54) : Image.network(it.icon, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie_rounded, color: Colors.white54))),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(child: Text(it.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                                  const SizedBox(width: 8),
                                  Text(label[kind]!, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                                ]),
                              ),
                            );
                          },
                        ),
            ),
          ]),
        ),
      ]),
    );
  }
}
