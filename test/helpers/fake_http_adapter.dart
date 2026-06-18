import 'dart:collection';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeAnswer = ResponseBody Function(RequestOptions request);

/// Answers requests from a prepared queue, so tests never use the network.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(Iterable<FakeAnswer> answers) : _answers = Queue.of(answers);

  final Queue<FakeAnswer> _answers;
  final List<Uri> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    if (_answers.isEmpty) throw StateError('Unexpected request: $options');
    return _answers.removeFirst()(options);
  }

  @override
  void close({bool force = false}) {}
}

FakeAnswer answer(
  String body, {
  int status = 200,
  String contentType = 'application/json;charset=utf-8',
}) {
  return (_) => ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: [contentType],
    },
  );
}

FakeAnswer failWith(DioExceptionType type, {Object? error}) {
  return (request) => throw DioException(
    requestOptions: request,
    type: type,
    error: error,
  );
}
