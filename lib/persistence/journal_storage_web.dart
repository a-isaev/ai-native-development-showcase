import 'dart:js_interop';

@JS('localStorage')
external _Storage get _storage;

extension type _Storage(JSObject _) implements JSObject {
  external JSString? getItem(JSString key);
  external void setItem(JSString key, JSString value);
  external void removeItem(JSString key);
}

String? read(String key) => _storage.getItem(key.toJS)?.toDart;
void write(String key, String value) => _storage.setItem(key.toJS, value.toJS);
void remove(String key) => _storage.removeItem(key.toJS);
