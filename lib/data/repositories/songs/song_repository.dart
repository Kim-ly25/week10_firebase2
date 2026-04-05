import '../../../model/songs/song.dart';

abstract class SongRepository {
  Future<List<Song>> fetchSongs({bool forceFetch = false});
  
  Future<Song?> fetchSongById(String id);

  //Increment the like count of the song with the given id and return the updated song
  Future<Song> likeSong(String id);
}
