import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:xml/xml.dart';

class Program {
  final String channel, title, desc;
  final DateTime start, stop;
  const Program({required this.channel, required this.title, required this.desc, required this.start, required this.stop});

  double progress(DateTime now) {
    final total = stop.difference(start).inSeconds;
    if (total <= 0) return 0;
    return (now.difference(start).inSeconds / total).clamp(0.0, 1.0);
  }
}

Program? currentOf(List<Program> l, DateTime now) {
  for (final p in l) {
    if (!p.start.isAfter(now) && p.stop.isAfter(now)) return p;
  }
  return null;
}

Program? nextOf(List<Program> l, DateTime now) {
  for (final p in l) {
    if (p.start.isAfter(now)) return p;
  }
  return null;
}

String hm(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

/// XMLTV time: 20261205120000 +0630
DateTime? parseXmltvTime(String? s) {
  if (s == null) return null;
  final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})\s*([+-]\d{4})?').firstMatch(s.trim());
  if (m == null) return null;
  var t = DateTime.utc(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!), int.parse(m[5]!), int.parse(m[6]!));
  final tz = m[7];
  if (tz != null) {
    final sign = tz[0] == '-' ? -1 : 1;
    final mins = int.parse(tz.substring(1, 3)) * 60 + int.parse(tz.substring(3, 5));
    t = t.subtract(Duration(minutes: sign * mins));
  }
  return t;
}

/// Handles plain or gzip XMLTV bytes. Runs inside an isolate (compute).
Map<String, List<Program>> parseXmltvBytes(Uint8List b) {
  if (b.length > 2 && b[0] == 0x1f && b[1] == 0x8b) b = Uint8List.fromList(gzip.decode(b));
  return parseXmltv(utf8.decode(b, allowMalformed: true));
}

/// Runs inside an isolate (compute). Keeps only programmes from now-1h to now+24h.
/// Keys are lower-cased channel ids.
Map<String, List<Program>> parseXmltv(String xml) {
  final now = DateTime.now().toUtc();
  final from = now.subtract(const Duration(hours: 1)), to = now.add(const Duration(hours: 24));
  final out = <String, List<Program>>{};
  if (xml.isEmpty) return out;
  final doc = XmlDocument.parse(xml);
  for (final e in doc.findAllElements('programme')) {
    final start = parseXmltvTime(e.getAttribute('start')), stop = parseXmltvTime(e.getAttribute('stop'));
    final ch = e.getAttribute('channel');
    if (start == null || stop == null || ch == null) continue;
    if (stop.isBefore(from) || start.isAfter(to)) continue;
    out.putIfAbsent(ch.toLowerCase(), () => []).add(Program(
      channel: ch,
      title: e.getElement('title')?.innerText.trim() ?? '',
      desc: e.getElement('desc')?.innerText.trim() ?? '',
      start: start,
      stop: stop,
    ));
  }
  for (final l in out.values) {
    l.sort((a, b) => a.start.compareTo(b.start));
  }
  return out;
}
