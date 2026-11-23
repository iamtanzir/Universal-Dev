import 'package:material_ui/material_ui.dart';

import '../services/ai_service.dart';
import '../services/link_service.dart';

/// AI Assistant powered by Chrome's Built-in AI (Gemini Nano).
///
/// Works on the Web build running in Chrome 138+. On every other platform
/// (and on non-Chrome browsers) the screen explains the limitation honestly
/// instead of pretending to work.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_Msg> _messages = <_Msg>[];
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;

    if (!AiService.isAvailable || !AiService.promptSupported) {
      setState(() => _messages.add(_Msg(
            role: _Role.assistant,
            text: 'এই প্ল্যাটফর্মে Chrome Built-in AI নেই।\n'
                'Web build চালাও Chrome 138+ এ — Gemini Nano লোকালি চলবে, '
                'কোনো API key বা ইন্টারনেট লাগবে না।',
          )));
      _scrollDown();
      return;
    }

    setState(() {
      _messages.add(_Msg(role: _Role.user, text: text));
      _busy = true;
      _input.clear();
    });
    _scrollDown();

    try {
      final reply = await AiService.prompt(
        text,
        systemPrompt: 'You are Universal Dev, a concise and helpful assistant. '
            'Reply in the user\'s language. Keep answers short.',
      );
      if (!mounted) return;
      setState(() => _messages.add(_Msg(role: _Role.assistant, text: reply)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(_Msg(
            role: _Role.assistant,
            text: 'ব্যর্থ: $e\n\nChrome-এ Built-in AI enabled আছে কিনা দেখো '
                '(chrome://flags/#optimization-guide-on-device-model).',
          )));
    } finally {
      if (mounted) setState(() => _busy = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Assistant')),
      body: Column(
        children: [
          _statusBanner(scheme),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 48, color: scheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            'Chrome Built-in AI (Gemini Nano)',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'লোকালি চলে — কোনো API key, কোনো ইন্টারনেট, কোনো খরচ নেই।',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      final isUser = m.role == _Role.user;
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          constraints: const BoxConstraints(maxWidth: 320),
                          decoration: BoxDecoration(
                            color: isUser
                                ? scheme.primary
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: SelectableText(
                            m.text,
                            style: TextStyle(
                              color: isUser
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          _inputBar(theme),
        ],
      ),
    );
  }

  Widget _statusBanner(ColorScheme scheme) {
    final ok = AiService.isAvailable && AiService.promptSupported;
    return Container(
      width: double.infinity,
      color: ok ? scheme.primaryContainer : scheme.errorContainer,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_outline : Icons.info_outline,
            size: 14,
            color: ok ? scheme.onPrimaryContainer : scheme.onErrorContainer,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              ok
                  ? 'Chrome AI প্রস্তুত · লোকালি চলছে'
                  : 'Chrome 138+ Web build-এ AI চালু হবে',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: ok ? scheme.onPrimaryContainer : scheme.onErrorContainer,
              ),
            ),
          ),
          if (!ok)
            TextButton(
              onPressed: () => LinkService.open(
                  'https://developer.chrome.com/docs/ai/built-in'),
              child: Text(
                'ডকস',
                style: TextStyle(
                  fontSize: 11,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _inputBar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: const InputDecoration(
                hintText: 'AI-কে কিছু জিজ্ঞেস করো…',
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _busy ? null : _send,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
            child: const Icon(Icons.send, size: 18),
          ),
        ],
      ),
    );
  }
}

enum _Role { user, assistant }

class _Msg {
  final _Role role;
  final String text;
  _Msg({required this.role, required this.text});
}
