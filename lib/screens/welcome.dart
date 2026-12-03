import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/welcome_messages.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onClose;
  final Future<String> Function() loadMessage;

  const WelcomeScreen({
    super.key,
    required this.onClose,
    this.loadMessage = nextWelcomeMessage,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const duration = Duration(seconds: 10);
  Timer? _timer;
  String? _message;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    String message;
    try {
      message = await widget.loadMessage().timeout(const Duration(seconds: 2));
    } catch (_) {
      message = welcomeMessages.first;
    }
    if (!mounted || _closed) return;
    setState(() => _message = message);
    _timer = Timer(duration, _close);
  }

  void _close() {
    if (!mounted || _closed) return;
    _closed = true;
    _timer?.cancel();
    widget.onClose();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff181818),
    body: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 64, 24, 48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Card(
                    color: const Color(0xff292326),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(color: Color(0xff74333b)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 38,
                            backgroundColor: Color(0xffb91c28),
                            child: Icon(Icons.favorite_rounded, color: Colors.white, size: 38),
                          ),
                          const SizedBox(height: 24),
                          const Text('Para Mariana', style: TextStyle(color: Color(0xffffaeb6), fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          if (_message == null)
                            const CircularProgressIndicator(color: Color(0xffffaeb6))
                          else ...[
                            Text(_message!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 27, height: 1.3, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 28),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 1, end: 0),
                              duration: duration,
                              builder: (context, value, child) => LinearProgressIndicator(
                                value: value,
                                backgroundColor: const Color(0xff4b3439),
                                color: const Color(0xffff8f9c),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text('El inventario se abrirá automáticamente', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: 12, right: 12, child: IconButton(
            tooltip: 'Cerrar bienvenida',
            onPressed: _close,
            icon: const Icon(Icons.close, color: Colors.white, size: 30),
          )),
        ],
      ),
    ),
  );
}
