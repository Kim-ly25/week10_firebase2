import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'week8-practise-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );
  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    //Return cache if available and not force fetch
    if(_cachedSongs != null && !forceFetch){
      return _cachedSongs!;
    }

    //Otherwise fetch from API
    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> artistJson = json.decode(response.body);

      List<Song> result = [];
      for (final entry in artistJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }

      // store in cache
      _cachedSongs = result;
      return _cachedSongs!;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load artists');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {}

  @override
  Future<Song> likeSong(String id) async {
    final Uri songUri = Uri.https(
      'week8-practise-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/$id.json',
    );

    final http.Response response = await http.get(songUri);
    if(response.statusCode == 200){
      final Map<String, dynamic> songData = json.decode(response.body);

      final currentLikes = songData[SongDto.likesKey] ?? 0;
      songData[SongDto.likesKey] = currentLikes + 1;
      
      //Update Firebase new likes count
      final http.Response updateLike = await http.patch(
        songUri,
        body: json.encode({SongDto.likesKey : songData[SongDto.likesKey]}),
      );
      if(updateLike.statusCode == 200){
        return SongDto.fromJson(id, songData);
      }else{
        throw Exception('Failed to update like');
      }
    }else{
      throw Exception('Failed fetch song');
    }
  }
}
