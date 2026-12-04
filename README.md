# Xtream Player (Flutter)

A Liquid Glass IPTV player for **your own** Xtream Codes accounts (M3U planned). It does not provide, host or sell any content.

## Run
```bash
bash setup.sh        # creates android/ + ios/ and patches network permissions
flutter run
```
Requires Flutter >= 3.27. `flutter_vlc_player` may need extra iOS Podfile settings; see its README.

## Done
Xtream + M3U sources (`tvg-id` / `url-tvg` drive the guide) · Home / Movies / Series / Live · Series seasons + episodes · EPG (now/next, schedule sheet, now-playing card) · Search with recents · Favourites (long-press a card or channel, or tap + on the hero) · Recently watched · Change source · Player with Native / VLC switch, speed, seek

## TODO
Resume position · Audio/subtitle track pickers · Chromecast/AirPlay · Downloads · Multiple profiles · PIN filter · EPG caching · M3U from local file

## CI
`.github/workflows/build.yml` builds an Android APK and an unsigned iOS build. Store release needs signing keys in GitHub Secrets.
