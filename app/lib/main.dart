import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'screens/sign_in.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets/brand.dart';

void main() {
  runApp(const DumbDateApp());
}

class DumbDateApp extends StatefulWidget {
  const DumbDateApp({super.key});

  @override
  State<DumbDateApp> createState() => _DumbDateAppState();
}

class _DumbDateAppState extends State<DumbDateApp> {
  final state = AppState();

  @override
  void initState() {
    super.initState();
    state.start(Uri.base);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'DumbDate | Swipe less, match more.',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => Column(children: [
          const SampleBanner(),
          Expanded(child: child!),
        ]),
        home: const Root(),
      ),
    );
  }
}

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.starting) return const Scaffold(body: SizedBox.shrink());
    return state.me == null ? const SignInScreen() : const HomeShell();
  }
}
