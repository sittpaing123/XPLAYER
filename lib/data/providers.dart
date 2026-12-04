import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'xtream_api.dart';

final accountProvider = StateProvider<Account?>((ref) => null);
final apiProvider = Provider<XtreamApi>((ref) => XtreamApi(ref.watch(accountProvider)!));

final vodProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).vod());
final vodCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('vod'));
final seriesProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).series());
final seriesCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('series'));
final liveProvider = FutureProvider<List<Item>>((ref) => ref.watch(apiProvider).live());
final liveCatsProvider = FutureProvider<List<Cat>>((ref) => ref.watch(apiProvider).categories('live'));
final episodesProvider = FutureProvider.family<Map<int, List<Episode>>, String>((ref, id) => ref.watch(apiProvider).episodes(id));
