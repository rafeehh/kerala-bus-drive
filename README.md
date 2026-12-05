# Kerala Bus Drive

A driving game set in Kerala, India. You drive a pink, fully decorated "CHOTU" bus around a
long closed loop through towns, backwaters, tea-covered hills and paddy fields. There is no
speed limit, and the weather changes with the landscape: heavy rain and mist in the hills,
light drizzle in the towns, with wipers sweeping across the windscreen.

Everything is generated in code with three.js - no image downloads, one HTML file.

## Play it

Live site: https://kerala-bus-drive-as5rpz.freebuff.site

To play from this folder, serve it over http (browsers refuse ES modules from `file://`):

```bash
python3 -m http.server 8000
# then open http://localhost:8000
```

Add `?t=0.64` to the URL to jump straight to the mountain section (0.1 town, 0.36 backwater,
0.61-0.64 hills, 0.9 paddy fields).

## Files

| Path | What it is |
| --- | --- |
| `index.html` | The whole game: scenery, bus, rain, wipers, HUD |
| `lib/three.module.js` | three.js r160, vendored so the game works offline |
| `lib/utils/BufferGeometryUtils.js` | three.js addon used to merge geometry |
| `android/` | Android wrapper that ships the game as an APK |

## Controls

The on-screen buttons work with mouse or touch: left/right to steer, the top pedal to
accelerate, the bottom one to brake, D/N/R for gears. "Cabin / Outside" switches between the
driver's seat and a chase view. "Full" goes fullscreen.

## Building the Android APK

`android/` contains a plain WebView activity. The game is served from the APK's own assets
over an intercepted `https://appassets.local/` origin, which keeps ES modules working while the
app stays completely offline (no INTERNET permission).

You need JDK 17 and Android SDK build-tools 34 + platform android-34, then:

```bash
cd android
./build.sh          # writes out/kerala-bus-drive.apk
```

The script copies `index.html` and `lib/` from the repo root into `android/assets/`, then runs
aapt2, javac, d8, zipalign and apksigner. It creates a local signing key on first run
(`kerala.keystore`, password `kerala123`). Replace it with your own key before publishing to
Google Play.
