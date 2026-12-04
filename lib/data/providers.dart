import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'epg.dart';
import 'models.dart';
import 'm3u.dart';
import 'source.dart';
import 'xtream_api.dart';

final accountProvider = StateProvider<Account?>((ref) => null);
final apiProvider = Provider<MediaSource>((ref) {
  final a = ref.watch(accountProvider)!;
  return a.isM3u ? M3uSource(a.m3u) : XtreamApi(a);
});

final vodProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).vod());
final vodCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('vod'));
final seriesProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).series());
final seriesCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('series'));
final liveProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).live());
final liveCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('live'));
final epgProvider = FutureProvider<Map<String, List<Program>>>((ref) => ref.watch(apiProvider).epg());
final episodesProvider = FutureProvider.family<Map<int, List<Episode>>, String>((ref, id) => ref.watch(apiProvider).episodes(id));
