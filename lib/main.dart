import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts ship inside the app (assets/google_fonts), so it looks right offline too.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  });
  final store = KolomiStore()..load();
  runApp(StoreScope(store: store, child: const KolomiApp()));
}

class KolomiApp extends StatelessWidget {
  const KolomiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final store = KolomiStore.of(context);
    return MaterialApp(
      title: 'Kolomi · save your spare change',
      debugShowCheckedModeBanner: false,
      theme: kolomiTheme(),
      // On a wide screen (the web link on a laptop), show the app in a phone-sized frame.
      builder: (context, child) => _PhoneFrame(child: child!),
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: !store.loaded
            ? const Scaffold(
                body: Center(child: CircularProgressIndicator(color: K.leaf)),
              )
            : store.onboarded
            ? const HomeShell()
            : const OnboardingScreen(),
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < 600) return child;
    final height = (size.height - 48).clamp(560.0, 900.0);
    return ColoredBox(
      color: K.leaf,
      child: Center(
        child: Container(
          width: 410,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(44),
            border: Border.all(color: K.ink, width: 10),
            boxShadow: const [BoxShadow(color: K.leafDark, blurRadius: 0, offset: Offset(12, 14))],
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: Size(390, height - 20)),
            child: child,
          ),
        ),
      ),
    );
  }
}
