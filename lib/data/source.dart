import 'epg.dart';
import 'models.dart';

/// Anything that can supply channels, movies, series and a guide (Xtream or M3U).
abstract class MediaSource {
  Future<void> validate();
  Future<List<Cat>> categories(String kind); // 'live' | 'vod' | 'series'
  Future<List<Item>> live();
  Future<List<Item>> vod();
  Future<List<Item>> series();
  Future<Map<int, List<Episode>>> episodes(String seriesId);
  Future<Map<String, List<Program>>> epg();
  String liveUrl(Item i);
  String movieUrl(Item i);
  String episodeUrl(Episode e);
}
