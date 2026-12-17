#!/usr/bin/env bash
# Builds the Flutter web app on Vercel (Vercel has no Flutter, so this fetches the stable SDK first).
set -euo pipefail
if [ ! -d "$HOME/flutter" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$HOME/flutter"
fi
export PATH="$HOME/flutter/bin:$PATH"
flutter config --no-analytics
flutter pub get
flutter build web --release
