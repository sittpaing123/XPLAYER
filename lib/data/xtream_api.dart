import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'epg.dart';
import 'models.dart';
import 'source.dart';
import 'dart:typed_data';

/// Minimal Xtream Codes client (player_api.php).
class XtreamApi implements MediaSource {
  XtreamApi(Account a)
      : acc = Account(host: _norm(a.host), user: a.user, pass: a.pass),
        _d = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 60)));
  final Account acc;
  final Dio _d;

  static String _norm(String h) {
    h = h.trim().replaceAll(RegExp(r'/+$'), '');
    return h.startsWith('http') ? h : 'http://$h';
  }

  Future<dynamic> _get(String action, [Map<String, dynamic>? q]) async {
    final r = await _d.get('${acc.host}/player_api.php', queryParameters: {
      'username': acc.user,
      'password': acc.pass,
      if (action.isNotEmpty) 'action': action,
      ...?q,
    });
    final d = r.data;
    return d is String ? jsonDecode(d) : d;
  }

  @override
  Future<void> validate() async {
    final d = await _get('');
    if (d is! Map || '${d['user_info']?['auth']}' != '1') throw Exception('Login failed. Check host, username and password.');
  }

  Future<List<Cat>> categories(String kind) async {
    final d = await _get('get_${kind}_categories') as List;
    return d.map((e) => Cat('${e['category_id']}', '${e['category_name']}')).toList();
  }

  List<Item> _items(dynamic d, String idKey) => (d as List)
      .map((e) => Item(
            id: '${e[idKey]}',
            name: '${e['name']}',
            icon: '${e['stream_icon'] ?? e['cover'] ?? ''}',
            cat: '${e['category_id'] ?? ''}',
            ext: '${e['container_extension'] ?? 'mp4'}',
            rating: '${e['rating'] ?? ''}',
            epgId: (e['epg_channel_id'] ?? '').toString(),
          ))
      .toList();

  Future<List<Item>> live() async => _items(await _get('get_live_streams'), 'stream_id');
  Future<List<Item>> vod() async => _items(await _get('get_vod_streams'), 'stream_id');
  Future<List<Item>> series() async => _items(await _get('get_series'), 'series_id');

  Future<Map<int, List<Episode>>> episodes(String seriesId) async {
    final d = await _get('get_series_info', {'series_id': seriesId});
    final eps = d['episodes'];
    final out = <int, List<Episode>>{};
    if (eps is Map) {
      eps.forEach((k, v) {
        out[int.parse('$k')] = (v as List)
            .map((e) => Episode(
                  id: '${e['id']}',
                  title: '${e['title']}',
                  ext: '${e['container_extension'] ?? 'mp4'}',
                  duration: '${e['info']?['duration'] ?? ''}',
                  season: int.parse('$k'),
                  num: int.tryParse('${e['episode_num']}') ?? 0,
                ))
            .toList();
      });
    }
    return out;
  }

  /// Full guide from xmltv.php, parsed off the UI thread. Keys are lower-cased channel ids.
  Future<Map<String, List<Program>>> epg() async {
    final r = await _d.get<List<int>>('${acc.host}/xmltv.php',
        queryParameters: {'username': acc.user, 'password': acc.pass},
        options: Options(responseType: ResponseType.bytes, receiveTimeout: const Duration(minutes: 3)));
    return compute(parseXmltvBytes, Uint8List.fromList(r.data ?? []));
  }

  @override
  String liveUrl(Item i) => '${acc.host}/live/${acc.user}/${acc.pass}/${i.id}.m3u8';
  @override
  String movieUrl(Item i) => '${acc.host}/movie/${acc.user}/${acc.pass}/${i.id}.${i.ext}';
  @override
  String episodeUrl(Episode e) => '${acc.host}/series/${acc.user}/${acc.pass}/${e.id}.${e.ext}';
}
