# Xtream Player (Flutter)

A Liquid Glass IPTV player for **your own** Xtream Codes accounts (M3U planned). It does not provide, host or sell any content.

## Run
```bash
bash setup.sh        # creates android/ + ios/ and patches network permissions
flutter run
```
Requires Flutter >= 3.27. `flutter_vlc_player` may need extra iOS Podfile settings; see its README.

## Done
Login (saved locally) · Home · Movies / Series / Live grids with category chips · Series seasons + episodes · Player with Native / VLC switch, speed, seek

## TODO
M3U parser · EPG (`xmltv.php`) · Search · Favourites + history · Audio/subtitle track pickers · Chromecast/AirPlay · Downloads · Profiles · PIN filter

## CI
`.github/workflows/build.yml` builds an Android APK and an unsigned iOS build. Store release needs signing keys in GitHub Secrets.
