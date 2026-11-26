import 'dart:convert';
import 'dart:js_interop';

@JS('document.createElement')
external _Anchor _createElement(JSString tag);

extension type _Anchor(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external void click();
}

void saveCsv(String csv) {
  final anchor = _createElement('a'.toJS)
    ..href = Uri.dataFromString(
      csv,
      mimeType: 'text/csv',
      encoding: utf8,
    ).toString().toJS
    ..download = 'access-review.csv'.toJS;
  anchor.click();
}
