import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'epg.dart';
import 'models.dart';
import 'source.dart';

class M3uData {
  final List<Item> live, vod, series;
  final Map<String, Map<int, List<Episode>>> episodes;
  final String epgUrl;
  const M3uData(this.live, this.vod, this.series, this.episodes, this.epgUrl);
}

/// Parses #EXTM3U text. Runs inside an isolate (compute).
M3uData parseM3u(String text) {
  final live = <Item>[], vod = <Item>[];
  final shows = <String, Item>{};
  final eps = <String, Map<int, List<Episode>>>{};
  var epgUrl = '';
  var attrs = <String, String>{};
  var name = '';
  var n = 0;
  final attrRe = RegExp(r'([\w-]+)="([^"]*)"');
  final epRe = RegExp(r'^(.*?)[\s._-]*[Ss](\d{1,2})\s*[Ee](\d{1,3})');
  final vidRe = RegExp(r'\.(mp4|mkv|avi|mov|wmv)(\?|$)');
  Map<String, String> readAttrs(String l) => {for (final m in attrRe.allMatches(l)) m[1]!.toLowerCase(): m[2]!};

  for (final raw in const LineSplitter().convert(text)) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('#EXTM3U')) {
      final a = readAttrs(line);
      epgUrl = (a['url-tvg'] ?? a['x-tvg-url'] ?? '').split(',').first;
      continue;
    }
    if (line.startsWith('#EXTINF')) {
      attrs = readAttrs(line);
      final c = line.lastIndexOf(',');
      name = c >= 0 ? line.substring(c + 1).trim() : '';
      if (name.isEmpty) name = attrs['tvg-name'] ?? '';
      continue;
    }
    if (line.startsWith('#')) continue;

    final id = '${n++}', group = attrs['group-title'] ?? '', logo = attrs['tvg-logo'] ?? '';
    final lower = line.toLowerCase(), nm = name.isEmpty ? line : name;
    final em = epRe.firstMatch(nm);
    final isSeries = lower.contains('/series/') || (em != null && !lower.contains('/live/'));
    final isVod = lower.contains('/movie/') || vidRe.hasMatch(lower);

    if (isSeries && em != null) {
      final show = em[1]!.trim(), key = show.toLowerCase();
      shows.putIfAbsent(key, () => Item(id: key, name: show.isEmpty ? nm : show, icon: logo, cat: group));
      final s = int.parse(em[2]!), e = int.parse(em[3]!);
      eps.putIfAbsent(key, () => {}).putIfAbsent(s, () => []).add(Episode(id: id, title: nm, ext: '', duration: '', season: s, num: e, url: line));
    } else if (isSeries || isVod) {
      vod.add(Item(id: id, name: nm, icon: logo, cat: group, url: line));
    } else {
      live.add(Item(id: id, name: nm, icon: logo, cat: group, epgId: attrs['tvg-id'] ?? '', url: line));
    }
    attrs = {};
    name = '';
  }
  for (final seasons in eps.values) {
    for (final l in seasons.values) {
      l.sort((a, b) => a.num.compareTo(b.num));
    }
  }
  return M3uData(live, vod, shows.values.toList(), eps, epgUrl);
}

class M3uSource implements MediaSource {
  M3uSource(this.url) : _d = Dio(BaseOptions(connectTimeout: const Duration(seconds: 20), receiveTimeout: const Duration(minutes: 3)));
  final String url;
  final Dio _d;
  Future<M3uData>? _p;

  Future<M3uData> _load() => _p ??= _fetch().catchError((Object e) {
        _p = null;
        throw e;
      });

  Future<M3uData> _fetch() async {
    final r = await _d.get<String>(url.trim(), options: Options(responseType: ResponseType.plain));
    return compute(parseM3u, r.data ?? '');
  }

  @override
  Future<void> validate() async {
    final d = await _load();
    if (d.live.isEmpty && d.vod.isEmpty && d.series.isEmpty) throw Exception('No channels found in this playlist.');
  }

  @override
  Future<List<Item>> live() async => (await _load()).live;
  @override
  Future<List<Item>> vod() async => (await _load()).vod;
  @override
  Future<List<Item>> series() async => (await _load()).series;

  @override
  Future<List<Cat>> categories(String kind) async {
    final d = await _load();
    final items = kind == 'live' ? d.live : kind == 'vod' ? d.vod : d.series;
    final names = <String>{for (final i in items) if (i.cat.isNotEmpty) i.cat};
    return [for (final c in names) Cat(c, c)];
  }

  @override
  Future<Map<int, List<Episode>>> episodes(String seriesId) async => (await _load()).episodes[seriesId] ?? {};

  @override
  Future<Map<String, List<Program>>> epg() async {
    final d = await _load();
    if (d.epgUrl.isEmpty) return {};
    final r = await _d.get<List<int>>(d.epgUrl, options: Options(responseType: ResponseType.bytes));
    return compute(parseXmltvBytes, Uint8List.fromList(r.data ?? []));
  }

  @override
  String liveUrl(Item i) => i.url;
  @override
  String movieUrl(Item i) => i.url;
  @override
  String episodeUrl(Episode e) => e.url;
}
