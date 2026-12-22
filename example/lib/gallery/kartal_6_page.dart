import 'package:example/gallery/gallery_scaffold.dart';
import 'package:kartal/kartal.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive playground for the new Kartal 6.0.0 extensions.
class Kartal6Page extends StatefulWidget {
  const Kartal6Page({super.key});

  @override
  State<Kartal6Page> createState() => _Kartal6PageState();
}

class _Kartal6PageState extends State<Kartal6Page> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController(text: '  kartal 6.0.0  ');
  String _formStatus = 'Not submitted yet';
  String _guardStatus = 'Tap a button to test Future.guard()';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runGuard({required bool shouldFail}) async {
    final result =
        await (shouldFail
                ? Future<String>.error(Exception('Simulated failure'))
                : Future<String>.value('Success payload'))
            .guard();
    if (!mounted) return;
    setState(() {
      _guardStatus = result ?? 'Returned null safely on error';
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return GalleryBody(
      children: [
        DemoSection(
          title: 'Form & Controller Extensions',
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    labelText: 'Input',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Text(
                  'trimmedText: "${_controller.ext.trimmedText}" | isNullOrEmpty: ${_controller.ext.isNullOrEmpty}',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        final ok = _formKey.ext.validateAndSave();
                        setState(
                          () => _formStatus = ok
                              ? 'Validated & saved!'
                              : 'Validation failed',
                        );
                      },
                      child: const Text('validateAndSave()'),
                    ),
                    OutlinedButton(
                      onPressed: () => _controller.ext.clearAndUnfocus(context),
                      child: const Text('clearAndUnfocus()'),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(_formStatus),
              ],
            ),
          ),
        ),
        DemoSection(
          title: 'Clipboard & Haptic',
          child: Wrap(
            spacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  await _controller.ext.trimmedText.copyToClipboard();
                  await KartalHaptic.light();
                  if (!context.mounted) return;
                  context.overlay.showSnack('Copied to clipboard');
                },
                icon: const Icon(Icons.copy),
                label: const Text('copyToClipboard() + Haptic'),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'DateTime Calendar Helpers',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('now.isToday: ${now.isToday}'),
              Text('now.startOfDay: ${now.startOfDay}'),
              Text('now.endOfDay: ${now.endOfDay}'),
            ],
          ),
        ),
        DemoSection(
          title: 'Future.guard()',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => _runGuard(shouldFail: false),
                    child: const Text('Run Success'),
                  ),
                  OutlinedButton(
                    onPressed: () => _runGuard(shouldFail: true),
                    child: const Text('Run Error'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_guardStatus),
            ],
          ),
        ),
      ],
    );
  }
}
