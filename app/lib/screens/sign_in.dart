import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/photo.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  List<DemoAccount> demoAccounts = [];
  String? error;
  String? busyEmail;

  @override
  void initState() {
    super.initState();
    AppScope.read(context).api
        .demoAccounts()
        .then((accounts) {
          if (mounted) setState(() => demoAccounts = accounts);
        })
        .catchError((_) {
          if (mounted)
            setState(
              () => error =
                  "Can't reach the DumbDate API. Is it running on port 8083?",
            );
        });
  }

  Future<void> signIn(String email, String password) async {
    setState(() {
      busyEmail = email;
      error = null;
    });
    try {
      await AppScope.read(context).signIn(email, password);
    } catch (exception) {
      if (mounted) setState(() => error = exception.toString());
    } finally {
      if (mounted) setState(() => busyEmail = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.paper,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 980;
          final form = _form();
          if (!wide) {
            return ListView(
              children: [
                SizedBox(height: 380, child: _hero(compact: true)),
                form,
              ],
            );
          }
          return Row(
            children: [
              Expanded(
                flex: 11,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _hero(compact: false),
                ),
              ),
              Expanded(
                flex: 9,
                child: Center(child: SingleChildScrollView(child: form)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _hero({required bool compact}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 0 : 32),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Photo(
            'images/photos/hero-signin.jpg',
            alignment: Alignment(0, 0.4),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.35, 0.6, 1],
                colors: [
                  Color(0x66000000),
                  Color(0x00000000),
                  Color(0x00000000),
                  Color(0xCC000000),
                ],
              ),
            ),
          ),
          Positioned(
            left: 40,
            top: 36,
            child: Wordmark(size: compact ? 22 : 26, color: Colors.white),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Swipe less,\nmatch more.',
                  style: display(
                    compact ? 44 : 76,
                    weight: FontWeight.w800,
                    color: Colors.white,
                    height: 0.98,
                  ),
                ),
                const SizedBox(height: 18),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Text(
                    'Real prompts, real photos, a few thoughtful profiles a day. Built for people who would rather be on the date than on the app.',
                    style: body(
                      compact ? 14 : 17,
                      color: Colors.white.withValues(alpha: 0.86),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!compact)
            Positioned(
              right: 36,
              top: 120,
              child: Container(
                width: 236,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 40,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AspectRatio(
                      aspectRatio: 1,
                      child: Photo(
                        'images/photos/lifestyle-coffee.jpg',
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Palette.accent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "It's a match",
                                  style: body(13, weight: FontWeight.w700),
                                ),
                                Text(
                                  'Coffee on Thursday?',
                                  style: body(12, color: Palette.muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _form() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back', style: display(44, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Sign in to see who\'s nearby today.',
              style: body(16, color: Palette.muted),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4D6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Demo site. Don't enter real details.",
                style: body(
                  14,
                  weight: FontWeight.w600,
                  color: const Color(0xFF5C4300),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'demo@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              onSubmitted: (_) =>
                  signIn(emailController.text, passwordController.text),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(error!, style: body(13, color: const Color(0xFFB3261E))),
            ],
            const SizedBox(height: 20),
            PillButton(
              label: 'Sign in',
              expand: true,
              busy: busyEmail == emailController.text && busyEmail != null,
              onPressed: () =>
                  signIn(emailController.text, passwordController.text),
            ),
            const SizedBox(height: 36),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'OR USE A DEMO ACCOUNT',
                    style: body(
                      11,
                      weight: FontWeight.w600,
                      color: Palette.muted,
                    ).copyWith(letterSpacing: 1),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Palette.line),
              ),
              child: Column(
                children: [
                  for (final account in demoAccounts) ...[
                    if (account != demoAccounts.first)
                      const Divider(height: 1, indent: 76),
                    _demoRow(account),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Demo accounts are made up and share the password swipe-less-123.',
              style: body(12.5, color: Palette.muted),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Text(
                  'New to DumbDate?',
                  style: body(14.5, color: Palette.inkSoft),
                ),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.base.resolve('/signup'),
                    webOnlyWindowName: '_self',
                  ),
                  child: Text(
                    'Create an account',
                    style: body(14.5, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _demoRow(DemoAccount account) {
    final busy = busyEmail == account.email;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: busyEmail == null
          ? () => signIn(account.email, account.password)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Avatar(account.photo, size: 44),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Continue as ${account.firstName}',
                    style: body(15, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(account.email, style: body(13, color: Palette.muted)),
                ],
              ),
            ),
            busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Palette.inkSoft,
                  ),
          ],
        ),
      ),
    );
  }
}
