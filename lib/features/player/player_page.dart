import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:video_player/video_player.dart';
import '../../core/glass.dart';
import '../../data/epg.dart';

enum Engine { native, vlc }

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key, required this.title, required this.url, this.programs = const []});
  final String title, url;
  final List<Program> programs;
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  Engine _engine = Engine.native;
  VideoPlayerController? _vp;
  VlcPlayerController? _vlc;
  bool _playing = true;
  double _speed = 1;
  String? _err;
  static const _speeds = [1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final o1 = _vp, o2 = _vlc;
    setState(() { _vp = null; _vlc = null; _err = null; });
    await o1?.dispose();
    await o2?.dispose();
    try {
      if (_engine == Engine.native) {
        final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
        _vp = c;
        await c.initialize();
        await c.setPlaybackSpeed(_speed);
        await c.play();
      } else {
        _vlc = VlcPlayerController.network(widget.url, autoPlay: true, hwAcc: HwAcc.auto);
      }
      if (mounted) setState(() => _playing = true);
    } catch (e) {
      if (mounted) setState(() => _err = 'Native player could not open this stream. Try the VLC engine.\n$e');
    }
  }

  @override
  void dispose() {
    _vp?.dispose();
    _vlc?.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_engine == Engine.native) {
      _playing ? _vp?.pause() : _vp?.play();
    } else {
      _playing ? _vlc?.pause() : _vlc?.play();
    }
    setState(() => _playing = !_playing);
  }

  void _cycleSpeed() {
    _speed = _speeds[(_speeds.indexOf(_speed) + 1) % _speeds.length];
    _vp?.setPlaybackSpeed(_speed);
    _vlc?.setPlaybackSpeed(_speed);
    setState(() {});
  }

  String _fmt(Duration d) {
    String t(int n) => n.toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:${t(d.inMinutes % 60)}:${t(d.inSeconds % 60)}' : '${t(d.inMinutes)}:${t(d.inSeconds % 60)}';
  }

  Widget _video() {
    if (_err != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_err!, textAlign: TextAlign.center)));
    if (_engine == Engine.native && _vp != null && _vp!.value.isInitialized) return Center(child: AspectRatio(aspectRatio: _vp!.value.aspectRatio, child: VideoPlayer(_vp!)));
    if (_engine == Engine.vlc && _vlc != null) return VlcPlayer(controller: _vlc!, aspectRatio: 16 / 9, placeholder: const Center(child: CircularProgressIndicator()));
    return const Center(child: CircularProgressIndicator());
  }

  Widget _controls() {
    final btn = GestureDetector(
      onTap: _toggle,
      child: Container(width: 56, height: 56, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.black, size: 32)),
    );
    Widget bar;
    if (_engine == Engine.native && _vp != null) {
      bar = ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: _vp!,
        builder: (_, v, __) {
          final total = v.duration.inMilliseconds.toDouble();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: SliderComponentShape.noThumb, overlayShape: SliderComponentShape.noOverlay, activeTrackColor: Colors.white, inactiveTrackColor: Colors.white24),
              child: Slider(value: total <= 0 ? 0 : v.position.inMilliseconds.clamp(0, total.toInt()).toDouble(), max: total <= 0 ? 1 : total, onChanged: (x) => _vp!.seekTo(Duration(milliseconds: x.toInt()))),
            ),
            Text('${_fmt(v.position)} / ${_fmt(v.duration)}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ]);
        },
      );
    } else {
      bar = const Text('Live / VLC controls', style: TextStyle(color: Colors.white70));
    }
    return Glass(radius: 36, padding: const EdgeInsets.all(10), child: Row(children: [btn, const SizedBox(width: 14), Expanded(child: bar)]));
  }

  Widget _engineSwitch() => Glass(
        radius: 28,
        padding: const EdgeInsets.all(5),
        child: Row(children: [
          for (final e in Engine.values)
            Expanded(
              child: GestureDetector(
                onTap: () { if (_engine != e) { _engine = e; _start(); } },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _engine == e ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(24)),
                  child: Text(e == Engine.native ? 'Native' : 'VLC', style: TextStyle(fontWeight: FontWeight.w700, color: _engine == e ? Colors.black : Colors.white)),
                ),
              ),
            ),
        ]),
      );

  List<Widget> _nowPlaying() {
    final now = DateTime.now();
    final cur = currentOf(widget.programs, now);
    if (cur == null) return [];
    final nx = nextOf(widget.programs, now);
    return [
      const SizedBox(height: 16),
      Glass(
        radius: 28,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Now playing', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(cur.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          Text('${hm(cur.start)} – ${hm(cur.stop)}', style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: cur.progress(now), minHeight: 4, backgroundColor: Colors.white24, color: Colors.white)),
          if (cur.desc.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(cur.desc, maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70))),
          if (nx != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text('Next · ${hm(nx.start)}  ${nx.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70))),
        ]),
      ),
    ];
  }

  Widget _row(String k, String v, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(k, style: const TextStyle(fontSize: 17)), Text(v, style: const TextStyle(color: Colors.white70, fontSize: 16))])),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(children: [
              Positioned.fill(child: ColoredBox(color: Colors.black, child: _video())),
              Positioned(top: MediaQuery.of(context).padding.top + 8, left: 16, child: GlassCircle(icon: Icons.chevron_left_rounded, size: 52, onTap: () => Navigator.pop(context))),
              Positioned(top: MediaQuery.of(context).padding.top + 8, right: 16, child: const GlassCircle(icon: Icons.cast_rounded, size: 52)), // TODO: cast
              Positioned(left: 12, right: 12, bottom: 12, child: _controls()),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              Text(widget.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ..._nowPlaying(),
              const SizedBox(height: 16),
              Glass(
                radius: 32,
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.fromLTRB(8, 4, 8, 10), child: Text('Playback engine', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600))),
                  _engineSwitch(),
                  Padding(padding: const EdgeInsets.all(10), child: Text(_engine == Engine.vlc ? 'VLC plays MKV, AVI, HEVC and more.' : 'Native uses the system player (best for HLS and MP4).', style: const TextStyle(color: Colors.white60))),
                  const Divider(color: Colors.white24, height: 1),
                  _row('Audio', 'Default'), // TODO: track picker
                  const Divider(color: Colors.white24, height: 1),
                  _row('Subtitles', 'Off'), // TODO: track picker
                  const Divider(color: Colors.white24, height: 1),
                  _row('Speed', '${_speed}×', onTap: _cycleSpeed),
                ]),
              ),
            ]),
          ),
        ]),
      );
}
