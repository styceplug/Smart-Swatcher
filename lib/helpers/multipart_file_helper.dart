import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

/// `MultipartFile.fromPath` without a content type sends every upload as
/// `application/octet-stream`, which is how post media ended up stored with
/// that type. This sets the real MIME type from the file name.
Future<http.MultipartFile> multipartFileFromPath(
  String field,
  String path, {
  String? filename,
}) {
  final mimeType = lookupMimeType(filename ?? path);
  final parts = mimeType?.split('/');
  return http.MultipartFile.fromPath(
    field,
    path,
    filename: filename,
    contentType:
        parts != null && parts.length == 2
            ? MediaType(parts[0], parts[1])
            : null,
  );
}
