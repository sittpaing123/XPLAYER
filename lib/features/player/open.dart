import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/epg.dart';
import '../../data/library.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../series/series_detail.dart';
import 'player_page.dart';

/// Opens a channel / movie in the player, or a series on its detail page. Records history.
void openItem(BuildContext context, WidgetRef ref, String kind, Item it) {
  if (kind == 'series') {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SeriesDetailPage(series: it)));
    return;
  }
  final src = ref.read(apiProvider);
  ref.read(libraryProvider.notifier).addHistory(kind, it);
  final live = kind == 'live';
  final List<Program> progs = live && it.epgId.isNotEmpty ? (ref.read(epgProvider).valueOrNull?[it.epgId.toLowerCase()] ?? const <Program>[]) : const <Program>[];
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PlayerPage(title: it.name, url: live ? src.liveUrl(it) : src.movieUrl(it), programs: progs),
    ),
  );
}
