# Units

A unit converter that just works: offline, fast, and private.

> Utility apps that just work. Free, open source (Apache 2.0), no ads,
> no tracking and no account.

Store links will appear here after the first release.

## Features (planned for 1.0)
- Convert across length, mass, temperature, volume, area, speed, time and digital storage
- Works fully offline, asks for no permissions
- Search units, keep favorites, swap with one tap
- Light, dark and high-contrast themes; large text up to 200%

## Privacy
This app collects, sends and sells no data. There is no analytics, ads or
crash-reporting SDK. See [PRIVACY.md](PRIVACY.md).

## Support the project
The app is and will stay free. There is one optional, one-time "Supporter"
purchase in Settings. Rating the app in the store helps just as much.

## Languages and accessibility
English, Portuguese (Brazil) and Spanish at launch. Works with TalkBack,
VoiceOver, large text and high contrast.

## Development
```sh
flutter pub get
flutter analyze
flutter test
```

## License
Apache License 2.0. See [LICENSE](LICENSE).

## Test build

Every merge to `main` puts a fresh APK on the [test-build pre-release](https://github.com/serenityapps/units/releases/tag/test-build).
On most phones, download the `arm64-v8a` APK, open it and allow your browser or file manager to install apps when Android asks.
Test builds use a throwaway signing key, so uninstall the previous test build before installing a new one.
