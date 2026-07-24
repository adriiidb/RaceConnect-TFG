import 'package:race_connect/models/campeonato.dart';
import 'package:race_connect/services/campeonato_service.dart';
import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';

class CampeonatosProvider extends BaseProvider<Campeonato> {

  
  
  
  Future<void> loadCampeonatos() async {
    int idClub = 0;
    String? idClubStorage = await StorageService.read('idClub');
    if (idClubStorage != null) idClub = int.parse(idClubStorage);
    await load(() => CampeonatosService.getCampeonatosClub(idClub));
  }

  
  
  
    Future<Campeonato> createCampeonato({
      required Campeonato campeonato,
    }) async {
      final nuevo = await CampeonatosService.createCampeonato(
        campeonato: campeonato,
      );
      addItem(nuevo);
      return nuevo;
    }
    
    Future<Campeonato> updateCampeonato({
      required Campeonato campeonato,
    }) async {
      final actualizado = await CampeonatosService.updateCampeonato(
        campeonato: campeonato,
      );

      updateItem((c) => c.id == actualizado.id, actualizado);

      return actualizado;
    }

  
  
  
  Future<void> deleteCampeonato(Campeonato campeonato) async {
    final old = findOne((c) => c.id == campeonato.id);
    if (old == null) return;

    removeItem((c) => c.id == campeonato.id);

    try {
      await CampeonatosService.deleteCampeonato(campeonato);
    } catch (e) {
      addItem(old); 
      rethrow;
    }
  }
}