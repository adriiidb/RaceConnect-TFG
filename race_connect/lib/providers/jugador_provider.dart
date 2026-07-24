import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';
import 'package:race_connect/models/jugador.dart';
import 'package:race_connect/services/jugadores_service.dart';

class JugadoresProvider extends BaseProvider<Jugador> {

  
  
  
  Future<void> loadPlayers() async {
    int idClub = 0;
    String? idClubStorage = await StorageService.read('idClub');
    idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
    await load(()=> JugadoresService.getPlayersClub(idClub)
    );
  }

  
  
  
  Future<void> createPlayer({
    required Jugador jugador
  }) async {
    try {
      final nuevo = await JugadoresService.createPlayer(jugador: jugador);
      addItem(nuevo);
    } catch (e) {
      rethrow;
    }
  }

  
  
  
  Future<void> updatePlayer({
    required Jugador jugador
  }) async {
    try {
      final updated = await JugadoresService.updatePlayer(
        jugador: jugador
      );

      updateItem((p) => p.id == jugador.id, updated);
    } catch (e) {
      rethrow;
    }
  }

  
  
  
  Future<void> deletePlayer({
    required Jugador jugador
  }) async {
    try {
      await JugadoresService.deletePlayer(
        jugador: jugador
      );

      removeItem((j) => j.id == jugador.id);
    } catch (e) {
      rethrow;
    }
  }
}