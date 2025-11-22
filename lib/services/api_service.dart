// lib/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:shivathuli/models/event_model.dart';
import 'package:shivathuli/models/group_model.dart';
import 'package:shivathuli/models/singer_model.dart';

import 'package:shivathuli/models/songDetails_model.dart';
import 'package:shivathuli/models/songList_model.dart';
import '../models/category_model.dart';

class ApiService {
  final Dio _dio = Dio();
 
  static const String baseUrl = 'https://shivathuli.in/api/V1';
  
  Future<List<Group>> fetchGroups() async {
    try {
      final response = await _dio.get('$baseUrl/groups');

      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((json) => Group.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load groups');
      }
    } catch (e) {
      print('Error fetching groups: $e');
      rethrow;
    }
  }
  Future<List<Category>> fetchCategories() async {
    try {
      final response = await _dio.get('$baseUrl/category');

      if (response.statusCode == 200) {
        final data = response.data as List;
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  Future<List<Singer>> fetchSingers() async {
    try {
      final response = await _dio.get('$baseUrl/singers');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        print('Fetched singers data: $data'); // Debug print
        return data
            .map((json) => Singer.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load singers');
      }
    } catch (e) {
      print('Error fetching singers: $e');
      rethrow;
    }
  }


  Future<Map<String, dynamic>> fetchSongList({
    required int type,
    required int id,
    int perPage = 10,
    String? cursor,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/songs',
        data: {
          'id': id,
          'type': type,
          'per_page': perPage,
          if (cursor != null) 'cursor': cursor,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> songsJson = data['data'];
        final songs = songsJson.map((json) => SongList.fromJson(json)).toList();
        final String? nextCursor = data['next_cursor'];

        return {'songs': songs, 'nextCursor': nextCursor};
      } else {
        throw Exception("Failed to load songs");
      }
    } catch (e) {
      print("Error fetching songs: $e");
      rethrow;
    }
  }



  Future<String> fetchStreamUrl({required String url}) async {
    try {
      final response = await _dio.post(url);

      if (response.statusCode == 200) {
        // Assuming the server returns the stream URL in response.data['url'] or similar
        return response.data['url'] ?? '';
      } else {
        throw Exception('Failed to fetch stream URL');
      }
    } catch (e) {
      print('Error fetching stream URL: $e');
      rethrow;
    }
  }

  Future<SongDetails> fetchSongById(String songId) async {
    try {
      // Option 1: Try GET first
      final response = await _dio.post('$baseUrl/song/$songId');

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        if (data is List && data.isNotEmpty)
          return SongDetails.fromJson(data.first);
        if (data is Map<String, dynamic>) return SongDetails.fromJson(data);
        throw Exception('Unexpected data format');
      } else {
        throw Exception('Failed to load song');
      }
    } on DioException catch (e) {
      // If GET fails with 404, try POST
      if (e.response?.statusCode == 404) {
        print('GET failed, trying POST...');
        final postResponse = await _dio.post(
          '$baseUrl/song',
          data: {'song_id': songId}, // check your API key name
        );

        if (postResponse.statusCode == 200) {
          final data = postResponse.data['data'] ?? postResponse.data;
          if (data is List && data.isNotEmpty)
            return SongDetails.fromJson(data.first);
          if (data is Map<String, dynamic>) return SongDetails.fromJson(data);
          throw Exception('Unexpected data format');
        } else {
          throw Exception('Failed to load song via POST');
        }
      }
      rethrow; // rethrow other errors
    }
  }

Future<Map<String, dynamic>> fetchEvents({
    int perPage = 5,
    String? cursor,
  }) async {
    try {
      final response = await _dio.get(
        '$baseUrl/events',
        data: {
          'per_page': perPage,
          if (cursor != null) 'cursor': cursor,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List<dynamic> eventsJson = data['data'];
        final events = eventsJson.map((json) => Event.fromJson(json)).toList();
        final String? nextCursor = data['next_cursor'];
        
        return {'events': events, 'nextCursor': nextCursor};
      } else {
        throw Exception('Failed to load events');
      }
    } catch (e) {
      print('Error fetching events: $e');
      rethrow;
    }
  }

}






  // Future<Map<String, dynamic>> fetchSongsByGroup({
  //   required int type,
  //   required int id,
  //   int perPage = 10,
  //   String? cursor,
  // }) async {
  //   try {
  //     final response = await _dio.post(
  //       '$baseUrl/songs',
  //       data: {
  //         'id': id,
  //         'type': type,
  //         'per_page': perPage,
  //         if (cursor != null) 'cursor': cursor,
  //       },
  //     );

  //     if (response.statusCode == 200) {
  //       final data = response.data;
  //       final List<dynamic> songsJson = data['data'];
  //       final songs = songsJson
  //           .map((json) => SongDetails.fromJson(json))
  //           .toList();
  //       final String? nextCursor = data['next_cursor'];

  //       return {'songs': songs, 'nextCursor': nextCursor};
  //     } else {
  //       throw Exception("Failed to load songs");
  //     }
  //   } catch (e) {
  //     print("Error fetching songs: $e");
  //     rethrow;
  //   }
  // }