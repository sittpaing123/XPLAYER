import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/glass.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/xtream_api.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _host = TextEditingController(), _user = TextEditingController(), _pass = TextEditingController();
  bool _busy = false;
  String? _err;

  Future<void> _go() async {
    setState(() { _busy = true; _err = null; });
    final acc = Account(_host.text.trim(), _user.text.trim(), _pass.text.trim());
    try {
      await XtreamApi(acc).login();
      final p = await SharedPreferences.getInstance();
      await p.setString('host', acc.host);
      await p.setString('user', acc.user);
      await p.setString('pass', acc.pass);
      ref.read(accountProvider.notifier).state = acc;
    } catch (e) {
      setState(() => _err = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String hint, TextEditingController c, {bool obscure = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Glass(
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(controller: c, obscureText: obscure, autocorrect: false, decoration: InputDecoration(hintText: hint, border: InputBorder.none)),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const GlowBackdrop(a: Color(0xFFFF6A3D), b: Color(0xFF3355FF)),
          SafeArea(
            child: ListView(padding: const EdgeInsets.all(24), children: [
              const SizedBox(height: 80),
              const Text('Add your account', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Enter the Xtream Codes details from your provider.', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 32),
              _field('Server (http://host:port)', _host),
              _field('Username', _user),
              _field('Password', _pass, obscure: true),
              if (_err != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_err!, style: const TextStyle(color: Color(0xFFFF8A8A)))),
              Align(alignment: Alignment.centerLeft, child: WhitePill(label: _busy ? 'Signing in…' : 'Sign in', icon: Icons.login_rounded, onTap: _busy ? null : _go)),
            ]),
          ),
        ]),
      );
}
