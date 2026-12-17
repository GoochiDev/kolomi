import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/jar.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _name = TextEditingController(text: 'Ada');
  int _page = 0;

  static const _slides = [
    (
      'Spend like normal.\nSave the change.',
      'Every time you pay, Kolomi rounds up to the next dollar. A \$4.60 coffee drops 40¢ into your jar.',
      0.25,
    ),
    ('Give your jar\na goal.', 'New laptop? Beach weekend? Name it, set a target, and watch your jar fill up.', 0.65),
    ('Lock it.\nNo peeking.', 'Lock a goal so you can\'t touch the money early. Future you says thanks.', 1.0),
  ];

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length) {
      _pages.nextPage(duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
    } else {
      KolomiStore.of(context).finishOnboarding(_name.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const KolomiLogo(size: 30),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: () =>
                          _pages.animateToPage(_slides.length, duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic),
                      child: const Text(
                        'Skip',
                        style: TextStyle(color: K.muted, fontWeight: FontWeight.w800),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final (i, (title, body, fill)) in _slides.indexed)
                      _Slide(
                        art: i == 2
                            ? Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Jar(fill: fill, size: 190),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: K.sun,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: K.ink, width: 3),
                                    ),
                                    child: const Icon(Icons.lock_rounded, size: 40, color: K.ink),
                                  ),
                                ],
                              )
                            : Jar(fill: fill, size: 190),
                        title: title,
                        body: body,
                      ),
                    _NameStep(controller: _name),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i <= _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 26 : 10,
                      height: 10,
                      decoration: BoxDecoration(color: i == _page ? K.leaf : K.line, borderRadius: BorderRadius.circular(10)),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _next, child: Text(last ? 'Start the demo' : 'Next')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.art, required this.title, required this.body});
  final Widget art;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 270,
          height: 270,
          decoration: const BoxDecoration(color: K.sun, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: art,
        ),
        const SizedBox(height: 36),
        Text(title, textAlign: TextAlign.center, style: K.display(32)),
        const SizedBox(height: 14),
        Text(
          body,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, color: K.muted, height: 1.4),
        ),
      ],
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text('What should\nwe call you?', style: K.display(32)),
          const SizedBox(height: 12),
          const Text(
            'This is a demo with sample spending, so you can try everything without signing up.',
            style: TextStyle(fontSize: 16, color: K.muted, height: 1.4),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              hintText: 'Your first name',
              prefixIcon: Icon(Icons.waving_hand_rounded, color: K.coral),
            ),
          ),
        ],
      ),
    );
  }
}
