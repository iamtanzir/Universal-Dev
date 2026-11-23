// Native (Android, iOS, Windows, macOS, Linux) stub.
//
// Chrome Built-in AI only exists in a browser runtime, so on native targets
// every capability reports `false` and the UI shows a clear "use the Web build"
// message instead of crashing at compile time.
class AiService {
  AiService._();

  static bool get isAvailable => false;
  static bool get promptSupported => false;
  static bool get summarizeSupported => false;
  static bool get translateSupported => false;
  static bool get detectSupported => false;

  static Future<String> prompt(String text, {String? systemPrompt}) async {
    throw UnsupportedError('AI is only available in the Web build (Chrome 138+).');
  }

  static Future<String> summarize(String text) async {
    throw UnsupportedError('AI is only available in the Web build (Chrome 138+).');
  }

  static Future<String> translate(
      String text, String source, String target) async {
    throw UnsupportedError('AI is only available in the Web build (Chrome 138+).');
  }
}
