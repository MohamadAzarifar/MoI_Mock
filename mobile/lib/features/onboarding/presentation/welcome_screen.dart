import 'dart:math';

import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import 'iran_outline_illustration.dart';

const _defaultDemoUserId = 'USR-DEMO-001';
final _phonePattern = RegExp(r'^09\d{9}$');

String _normalizeDigits(String value) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final code in value.runes) {
    final ch = String.fromCharCode(code);
    final p = persian.indexOf(ch);
    if (p >= 0) {
      buffer.write(p);
      continue;
    }
    final a = arabic.indexOf(ch);
    if (a >= 0) {
      buffer.write(a);
      continue;
    }
    buffer.write(ch);
  }
  return buffer.toString();
}

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});
  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  int slide = 0;
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  String? sentOtp;
  bool otpSent = false;
  bool phoneError = false;
  bool otpError = false;
  bool busy = false;
  bool ssoBusy = false;

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  String get normalizedPhone =>
      _normalizeDigits(phoneController.text.trim());

  bool get phoneValid => _phonePattern.hasMatch(normalizedPhone);

  Future<void> _sendOtp() async {
    final valid = phoneValid;
    setState(() {
      phoneError = !valid;
      otpError = false;
    });
    if (!valid || busy || ssoBusy) return;
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final code = (10000 + Random().nextInt(90000)).toString();
    setState(() {
      sentOtp = code;
      otpSent = true;
      busy = false;
      otpController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L.message722(code))),
    );
  }

  Future<void> _verifyOtp() async {
    final entered = _normalizeDigits(otpController.text.trim());
    final match = sentOtp != null && entered == sentOtp;
    setState(() => otpError = !match);
    if (!match || busy || ssoBusy) return;
    setState(() => busy = true);
    final repo = ref.read(repositoryProvider);
    await runAction(context, () => repo.login(_defaultDemoUserId));
    if (mounted) setState(() => busy = false);
  }

  Future<void> _loginSso() async {
    if (busy || ssoBusy) return;
    setState(() => ssoBusy = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final repo = ref.read(repositoryProvider);
    await runAction(context, () => repo.login(_defaultDemoUserId));
    if (mounted) setState(() => ssoBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final onboarding = !repo.settings.flag('onboarded');
    final locked = busy || ssoBusy;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              key: const PageStorageKey('welcome'),
              padding: const EdgeInsetsDirectional.fromSTEB(
                Brand.spaceLg,
                Brand.spaceMd,
                Brand.spaceLg,
                Brand.spaceXl,
              ),
              children: [
                const _WelcomeHero(
                  brand: L.message003,
                  tagline: L.message594,
                ),
                const SizedBox(height: Brand.spaceXl),
                if (onboarding) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: i == slide ? 28 : 8,
                        height: 8,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: i == slide
                              ? Brand.primary
                              : Colors.blueGrey.shade200,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Brand.spaceLg),
                  FilledButton(
                    onPressed: () => slide < 2
                        ? setState(() => slide++)
                        : repo.configure({'onboarded': true}),
                    child: Text(slide < 2 ? L.message597 : L.message598),
                  ),
                  if (slide > 0) ...[
                    const SizedBox(height: Brand.spaceMd),
                    OutlinedButton(
                      onPressed: () => setState(() => slide--),
                      child: const Text(L.message599),
                    ),
                  ],
                  TextButton(
                    onPressed: () => repo.configure({'onboarded': true}),
                    child: const Text(L.message600),
                  ),
                ] else ...[
                  Text(
                    L.message603,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Brand.spaceLg),
                  TextField(
                    key: const Key('login-phone'),
                    controller: phoneController,
                    enabled: !locked,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9۰-۹٠-٩]'),
                      ),
                      LengthLimitingTextInputFormatter(11),
                    ],
                    decoration: InputDecoration(
                      labelText: L.message716,
                      hintText: L.message717,
                      errorText: phoneError ? L.message720 : null,
                    ),
                    onChanged: (_) {
                      if (phoneError || otpSent) {
                        setState(() {
                          phoneError = false;
                          if (otpSent) {
                            otpSent = false;
                            sentOtp = null;
                            otpError = false;
                            otpController.clear();
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: Brand.spaceMd),
                  if (!otpSent)
                    FilledButton(
                      key: const Key('login-send-otp'),
                      onPressed: locked ? null : _sendOtp,
                      child: Text(
                        busy ? '${L.message718}…' : L.message718,
                      ),
                    )
                  else ...[
                    TextField(
                      key: const Key('login-otp'),
                      controller: otpController,
                      enabled: !locked,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9۰-۹٠-٩]'),
                        ),
                        LengthLimitingTextInputFormatter(5),
                      ],
                      decoration: InputDecoration(
                        labelText: L.message719,
                        errorText: otpError ? L.message721 : null,
                      ),
                      onChanged: (_) {
                        if (otpError) setState(() => otpError = false);
                      },
                    ),
                    const SizedBox(height: Brand.spaceMd),
                    FilledButton(
                      key: const Key('login'),
                      onPressed: locked ? null : _verifyOtp,
                      child: Text(busy ? '${L.message603}…' : L.message603),
                    ),
                    TextButton(
                      onPressed: locked ? null : _sendOtp,
                      child: const Text(L.message718),
                    ),
                  ],
                  const SizedBox(height: Brand.spaceXl),
                  const Divider(),
                  const SizedBox(height: Brand.spaceXl),
                  OutlinedButton(
                    key: const Key('login-sso'),
                    onPressed: locked ? null : _loginSso,
                    child: Text(
                      ssoBusy ? '${L.message723}…' : L.message723,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.brand, required this.tagline});

  final String brand, tagline;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Brand.radiusXl),
      child: SizedBox(
        height: 320,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF05080F)),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                Brand.spaceLg,
                Brand.spaceMd,
                Brand.spaceLg,
                88,
              ),
              child: IranOutlineIllustration(),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x0005080F),
                    Color(0x2205080F),
                    Color(0xB3173B68),
                    Brand.primary,
                  ],
                  stops: [0, .5, .78, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Brand.spaceXl,
                Brand.spaceLg,
                Brand.spaceXl,
                Brand.spaceXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Text(
                    brand,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF8EE5DA).withValues(alpha: .95),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
