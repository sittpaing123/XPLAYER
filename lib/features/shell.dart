import 'package:flutter/material.dart';
import '../core/glass.dart';
import '../data/providers.dart';
import 'catalog/catalog_page.dart';
import 'home/home_page.dart';
import 'live/live_guide_page.dart';
import 'search/search_page.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  static const _tabs = ['Home', 'Movies', 'Series', 'Live'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        IndexedStack(index: _i, children: [
          const HomePage(),
          CatalogPage(title: 'Movies', kind: 'vod', items: vodProvider, cats: vodCatsProvider, a: const Color(0xFF16D9B0), b: const Color(0xFFB83DFF)),
          CatalogPage(title: 'Series', kind: 'series', items: seriesProvider, cats: seriesCatsProvider, a: const Color(0xFFFF3D6E), b: const Color(0xFF2B8CFF)),
          const LiveGuidePage(),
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
              GlassCircle(icon: Icons.search_rounded, size: 58, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPage()))),
            ]),
          ),
        ),
      ]),
    );
  }
}
