import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import 'root_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final String name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    await AppScope.of(context).library.setDisplayName(name);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const RootShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Scaffold(
      backgroundColor: id.bg,
      body: Stack(
        children: <Widget>[
          if (id.grain)
            const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Spacer(),
                  const CassetteMark(width: 74),
                  const SizedBox(height: 26),
                  Text('اسمك إيه؟', style: id.display(30)),
                  const SizedBox(height: 8),
                  Text('مفيش حساب. البحث وتشغيل الأغاني من الكتالوج محتاجين إنترنت.', style: id.body(12.5, color: id.muted)),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: id.surface,
                      borderRadius: BorderRadius.circular(id.radiusSmall),
                      border: Border.all(color: id.line, width: id.borderWidth),
                    ),
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _continue(),
                      style: id.body(15, color: id.text),
                      cursorColor: id.accent,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        hintText: 'اكتب اسمك',
                        hintStyle: id.body(13, color: id.muted),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _saving ? null : _continue,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: id.accent,
                        borderRadius: BorderRadius.circular(id.radiusSmall),
                        boxShadow: id.hardShadow
                            ? <BoxShadow>[BoxShadow(color: id.bgAlt, offset: id.shadowOffset)]
                            : null,
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                          : Text('يلا بينا',
                              style: id.body(15, color: id.onAccent, weight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
