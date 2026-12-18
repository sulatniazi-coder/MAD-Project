FindIt - setup
1. Unzip this folder.
2. Open a terminal inside it and run:  flutter create .
   (this adds the android/ios folders; it will NOT overwrite lib/ or pubspec.yaml)
3. Run:  flutter pub get
4. Open the folder in Android Studio and press Run.

Already have a Flutter project? Just copy lib/ over yours and merge the
dependencies (shared_preferences, crypto) from pubspec.yaml into yours.
