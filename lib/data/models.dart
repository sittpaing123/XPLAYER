class Account {
  final String host, user, pass, m3u;
  const Account({this.host = '', this.user = '', this.pass = '', this.m3u = ''});
  bool get isM3u => m3u.isNotEmpty;
}

class Cat {
  final String id, name;
  const Cat(this.id, this.name);
}

class Item {
  final String id, name, icon, cat, ext, rating, epgId, url;
  const Item({required this.id, required this.name, this.icon = '', this.cat = '', this.ext = 'mp4', this.rating = '', this.epgId = '', this.url = ''});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'icon': icon, 'cat': cat, 'ext': ext, 'rating': rating, 'epgId': epgId, 'url': url};
  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: '${j['id']}', name: '${j['name']}', icon: '${j['icon'] ?? ''}', cat: '${j['cat'] ?? ''}',
        ext: '${j['ext'] ?? 'mp4'}', rating: '${j['rating'] ?? ''}', epgId: '${j['epgId'] ?? ''}', url: '${j['url'] ?? ''}',
      );
}

class Episode {
  final String id, title, ext, duration, url;
  final int season, num;
  const Episode({required this.id, required this.title, required this.ext, required this.duration, required this.season, required this.num, this.url = ''});
}
