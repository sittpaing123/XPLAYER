class Account {
  final String host, user, pass;
  const Account(this.host, this.user, this.pass);
}

class Cat {
  final String id, name;
  const Cat(this.id, this.name);
}

class Item {
  final String id, name, icon, cat, ext, rating;
  const Item({required this.id, required this.name, this.icon = '', this.cat = '', this.ext = 'mp4', this.rating = ''});
}

class Episode {
  final String id, title, ext, duration;
  final int season, num;
  const Episode({required this.id, required this.title, required this.ext, required this.duration, required this.season, required this.num});
}
