import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'data/models.dart';
import 'data/providers.dart';
import 'features/login/login_page.dart';
import 'features/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  final h = p.getString('host') ?? '', u = p.getString('user') ?? '', w = p.getString('pass') ?? '', m = p.getString('m3u') ?? '';
  final saved = (m.isNotEmpty || (h.isNotEmpty && u.isNotEmpty)) ? Account(host: h, user: u, pass: w, m3u: m) : null;
  runApp(ProviderScope(
    overrides: [accountProvider.overrideWith((ref) => saved)],
    child: const App(),
  ));
}

class App extends ConsumerWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acc = ref.watch(accountProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Xtream Player',
      theme: buildTheme(),
      home: acc == null ? const LoginPage() : const Shell(),
    );
  }
}
