import 'dart:js_interop';

@JS('UniversalDevAI')
external UniversalDevAI? get universalDevAI;

extension type UniversalDevAI._(JSObject _) implements JSObject {
  external bool get supportedPrompt;
  external bool get supportedSummarize;
  external bool get supportedTranslate;
  external bool get supportedDetect;
  external JSPromise<JSString> prompt(JSString text, JSString? systemPrompt);
  external JSPromise<JSString> summarize(JSString text);
  external JSPromise<JSString> translate(
      JSString text, JSString sourceLanguage, JSString targetLanguage);
}

class AiService {
  AiService._();

  static UniversalDevAI? get _api => universalDevAI;

  static bool get isAvailable => _api != null;
  static bool get promptSupported => _api?.supportedPrompt ?? false;
  static bool get summarizeSupported => _api?.supportedSummarize ?? false;
  static bool get translateSupported => _api?.supportedTranslate ?? false;
  static bool get detectSupported => _api?.supportedDetect ?? false;

  static Future<String> prompt(String text, {String? systemPrompt}) async {
    final api = _api;
    if (api == null || !api.supportedPrompt) {
      throw StateError('Prompt API unavailable');
    }
    final res = await api.prompt(text.toJS, systemPrompt?.toJS).toDart;
    return res.toDart;
  }

  static Future<String> summarize(String text) async {
    final api = _api;
    if (api == null || !api.supportedSummarize) {
      throw StateError('Summarizer unavailable');
    }
    final res = await api.summarize(text.toJS).toDart;
    return res.toDart;
  }

  static Future<String> translate(
      String text, String source, String target) async {
    final api = _api;
    if (api == null || !api.supportedTranslate) {
      throw StateError('Translator unavailable');
    }
    final res =
        await api.translate(text.toJS, source.toJS, target.toJS).toDart;
    return res.toDart;
  }
}
