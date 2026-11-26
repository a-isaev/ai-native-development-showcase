Never _unsupported() =>
    throw UnsupportedError('Browser decision storage requires a browser');

String? read(String key) => _unsupported();
void write(String key, String value) => _unsupported();
void remove(String key) => _unsupported();
