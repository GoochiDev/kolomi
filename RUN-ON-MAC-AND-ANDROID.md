# Run Kolomi on your Mac (iPhone simulator) and on Android

You need **Flutter 3.50 or newer** on the Mac. The app uses the new `material_ui` package, which older Flutter versions don't have.

## 1. Get the code onto your Mac
1. Download **kolomi-app-source.zip** from this task's files.
2. Open **Finder** (the blue smiling face icon on the left end of the Dock, the strip of app icons at the bottom of the screen).
3. Click **Downloads** in the Finder sidebar (the list down the left side of the Finder window).
4. Double-click **kolomi-app-source.zip**. A folder named **kolomi-app** appears next to it.

## 2. Open Terminal in that folder
1. Press **Command + Space**. The Spotlight search bar opens in the middle of the screen.
2. Type `Terminal` and press **Return**.
3. In the Terminal window, type these one at a time and press **Return** after each:

```bash
cd ~/Downloads/kolomi-app
flutter --version
```

If the first line says a version lower than 3.50, run `flutter upgrade` and wait for it to finish.

## 3. Run on the iPhone simulator
1. Check that Xcode is ready:

```bash
flutter doctor
```

   The **Xcode** line should have a green tick. If it shows a cross, follow the fix it prints under that line.

2. Open the simulator:

```bash
open -a Simulator
```

   An iPhone window opens. To pick another phone, use the **File** menu in the menu bar (the strip at the very top of the screen) > **Open Simulator** > pick an iPhone.

3. Run the app:

```bash
flutter pub get
flutter run
```

   If Terminal lists more than one device, type the number next to the iPhone and press **Return**. The first iOS build takes a few minutes; later ones are quick.

4. While it runs, press **r** in Terminal to reload after a code change, and **q** to stop.

## 4. Run on your own iPhone (optional)
1. Plug the iPhone into the Mac with a cable and tap **Trust** on the phone.
2. In Terminal: `open ios/Runner.xcworkspace`. Xcode opens.
3. In Xcode's left sidebar (the file list), click **Runner** at the very top (blue icon).
4. In the middle of the window, click the **Signing & Capabilities** tab (a row of tabs near the top of the middle area).
5. Under **Signing**, open the **Team** drop-down and pick your Apple ID (choose **Add an Account…** if it's empty).
6. Change **Bundle Identifier** to something only yours, for example `com.yourname.kolomi`.
7. Back in Terminal: `flutter run`, then pick your iPhone.
8. If the iPhone says the developer isn't trusted: on the phone open **Settings > General > VPN & Device Management**, tap your Apple ID, then **Trust**.

## 5. Run on Android
**Emulator (Android Studio):**
1. Open **Android Studio**.
2. On the welcome window, click **More Actions** (middle of the window) > **Virtual Device Manager**. If a project is already open, use the **Tools** menu in the menu bar at the top > **Device Manager**; it opens as a panel on the right side.
3. Click the **▶** (play) button next to a phone. If the list is empty, click **+** (top of the panel) > **Create Virtual Device**, pick **Pixel**, then **Next** until **Finish**.
4. When the emulator shows a home screen, go back to Terminal and run `flutter run`, then pick the Android device.

**Your own Android phone:**
1. On the phone: **Settings > About phone**, then tap **Build number** 7 times until it says you're a developer.
2. Go back to **Settings > System > Developer options** and turn on **USB debugging**.
3. Plug the phone into the Mac and tap **Allow** on the phone's pop-up.
4. In Terminal: `flutter devices` (your phone should be listed), then `flutter run`.

## 6. Web, tests and screenshots
```bash
flutter run -d chrome                               # opens Kolomi in Chrome
flutter test                                        # round-up maths tests
flutter test --update-goldens --tags screenshots    # fresh PNGs of every screen in test/shots/
```

The screenshots are 1170 x 2532, the size of an iPhone screen, so you can drop them straight into the explainer's phone shots.
