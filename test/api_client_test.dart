import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  group('ApiClient - Experience', () {
    const newExperience = Experience(
      title: 'Magang Mobile Developer',
      description: 'Membuat aplikasi Flutter.',
      category: 'internship',
    );

    test(
      'getExperiences mengubah JSON dari Django menjadi List<Experience>',
      () async {
        final client = MockClient((request) async {
          // GET publik: tidak boleh mengirim token.
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/experiences/');
          expect(request.headers.containsKey('Authorization'), isFalse);

          return http.Response(
            jsonEncode([
              {
                'id': '11111111-1111-1111-1111-111111111111',
                'title': 'Magang Mobile Developer',
                'description': 'Membuat aplikasi Flutter.',
                'category': 'internship',
                'category_display': 'Internship',
                'thumbnail': null,
                'thumbnail_url': '',
                'started_at': '2026-06-01T00:00:00Z',
                'ended_at': null,
                'is_ongoing': true,
                'star_count': 2,
              },
            ]),
            200,
          );
        });
        final api = ApiClient(client: client, baseUrl: 'http://test');

        final experiences = await api.getExperiences();

        expect(experiences, hasLength(1));
        final experience = experiences.first;
        expect(experience.title, 'Magang Mobile Developer');
        expect(experience.categoryDisplay, 'Internship');
        expect(experience.startedAt, DateTime.utc(2026, 6, 1));
        expect(experience.endedAt, isNull);
        expect(experience.thumbnail, isNull);
        expect(experience.starCount, 2);
      },
    );

    test(
      'createExperience mengirim token dan tidak mengirim field read-only',
      () async {
        late http.Request sentRequest;
        final client = MockClient((request) async {
          sentRequest = request;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          // Django membalas data yang tersimpan + field dari server.
          return http.Response(
            jsonEncode({
              ...body,
              'id': '22222222-2222-2222-2222-222222222222',
              'category_display': 'Internship',
            }),
            201,
          );
        });
        final api = ApiClient(client: client, baseUrl: 'http://test');

        final created = await api.createExperience(
          newExperience,
          token: 'abc123',
        );

        // Header token terkirim dengan benar.
        expect(sentRequest.method, 'POST');
        expect(sentRequest.headers['Authorization'], 'Token abc123');

        // Body hanya berisi data dari pengguna (includeToJson: false bekerja).
        final sentBody = jsonDecode(sentRequest.body) as Map<String, dynamic>;
        expect(sentBody['title'], 'Magang Mobile Developer');
        expect(sentBody['category'], 'internship');
        expect(sentBody.containsKey('id'), isFalse);
        expect(sentBody.containsKey('category_display'), isFalse);
        expect(sentBody['started_at'], isNull);

        // Respons 201 dibaca kembali menjadi objek Experience.
        expect(created.id, '22222222-2222-2222-2222-222222222222');
        expect(created.categoryDisplay, 'Internship');
      },
    );

    test(
      'createExperience melempar ApiException 401 jika token tidak valid',
      () async {
        final client = MockClient(
          (_) async => http.Response('{"detail": "Invalid token."}', 401),
        );
        final api = ApiClient(client: client, baseUrl: 'http://test');

        await expectLater(
          api.createExperience(newExperience, token: 'token-lama'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );
  });
}
