import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class Entry {
  final String kind; // 'live' | 'vod' | 'series'
  final Item item;
  const Entry(this.kind, this.item);
  String get key => '$kind:${item.id}';
  Map<String, dynamic> toJson() => {'k': kind, 'i': item.toJson()};
  factory Entry.fromJson(Map<String, dynamic> j) => Entry('${j['k']}', Item.fromJson(Map<String, dynamic>.from(j['i'])));
}

class Library {
  final List<Entry> favs, history;
  const Library([this.favs = const [], this.history = const []]);
}

class LibraryNotifier extends StateNotifier<Library> {
  LibraryNotifier() : super(const Library()) {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    List<Entry> read(String k) {
      final s = p.getString(k);
      if (s == null) return [];
      try {
        return (jsonDecode(s) as List).map((e) => Entry.fromJson(Map<String, dynamic>.from(e))).toList();
      } catch (_) {
        return [];
      }
    }
    state = Library(read('favs'), read('history'));
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('favs', jsonEncode(state.favs.map((e) => e.toJson()).toList()));
    await p.setString('history', jsonEncode(state.history.map((e) => e.toJson()).toList()));
  }

  bool isFav(String kind, Item i) => state.favs.any((e) => e.key == '$kind:${i.id}');

  void toggleFav(String kind, Item i) {
    final key = '$kind:${i.id}';
    final favs = [...state.favs];
    final at = favs.indexWhere((e) => e.key == key);
    at >= 0 ? favs.removeAt(at) : favs.insert(0, Entry(kind, i));
    state = Library(favs, state.history);
    _save();
  }

  void addHistory(String kind, Item i) {
    final key = '$kind:${i.id}';
    final h = [Entry(kind, i), ...state.history.where((e) => e.key != key)].take(20).toList();
    state = Library(state.favs, h);
    _save();
  }

  void reset() => state = const Library();
}

final libraryProvider = StateNotifierProvider<LibraryNotifier, Library>((ref) => LibraryNotifier());
