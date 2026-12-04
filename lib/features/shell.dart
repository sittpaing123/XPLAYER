import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/glass.dart';
import '../data/providers.dart';
import 'catalog/catalog_page.dart';
import 'home/home_page.dart';
import 'player/player_page.dart';
import 'series/series_detail.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int _i = 0;
  static const _tabs = ['Home', 'Movies', 'Series', 'Live'];

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiProvider);
    return Scaffold(
      body: Stack(children: [
        IndexedStack(index: _i, children: [
          const HomePage(),
          CatalogPage(
            title: 'Movies', items: vodProvider, cats: vodCatsProvider,
            a: const Color(0xFF16D9B0), b: const Color(0xFFB83DFF),
            onTap: (c, it) => Navigator.push(c, MaterialPageRoute(builder: (_) => PlayerPage(title: it.name, url: api.movieUrl(it.id, it.ext)))),
          ),
          CatalogPage(
            title: 'Series', items: seriesProvider, cats: seriesCatsProvider,
            a: const Color(0xFFFF3D6E), b: const Color(0xFF2B8CFF),
            onTap: (c, it) => Navigator.push(c, MaterialPageRoute(builder: (_) => SeriesDetailPage(series: it))),
          ),
          CatalogPage(
            title: 'Live', items: liveProvider, cats: liveCatsProvider,
            a: const Color(0xFFFFB84D), b: const Color(0xFF7B3DFF),
            onTap: (c, it) => Navigator.push(c, MaterialPageRoute(builder: (_) => PlayerPage(title: it.name, url: api.liveUrl(it.id)))),
          ),
        ]),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              Expanded(
                child: Glass(
                  radius: 32,
                  padding: const EdgeInsets.all(6),
                  child: Row(children: [
                    for (var n = 0; n < _tabs.length; n++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _i = n),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _i == n ? Colors.white.withValues(alpha: .25) : Colors.transparent, borderRadius: BorderRadius.circular(26)),
                            child: Text(_tabs[n], style: TextStyle(fontWeight: FontWeight.w700, color: _i == n ? Colors.white : Colors.white70)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              const GlassCircle(icon: Icons.search_rounded, size: 58), // TODO: search page
            ]),
          ),
        ),
      ]),
    );
  }
}
