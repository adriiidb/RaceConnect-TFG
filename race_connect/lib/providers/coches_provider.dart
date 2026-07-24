import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';
import 'package:race_connect/models/coche.dart';
import 'package:race_connect/services/coches_service.dart';

class CochesProvider extends BaseProvider<Coche> {

  
  
  
  Future<void> loadCoches() async {
    int idClub = 0;
    String? idClubStorage = await StorageService.read('idClub');
    idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
    await load(()=> CochesService.getCochesClub(idClub)
    );
  }

  
  
  
  Future<void> createCoche({
    required Coche coche,
  }) async {
    final nuevo = await CochesService.createCoche(coche: coche,);

    addItem(nuevo);
  }

  
  
  
  Future<void> updateCoche({
    required Coche coche,
  }) async {
    final updated = await CochesService.updateCoche(
      coche: coche,
    );

    updateItem((c) => c.id == coche.id, updated);
  }

  
  
  
  Future<void> deleteCoche(Coche coche) async {
    final old = findOne((c) => c.id == coche.id);
    if (old == null) return;

    removeItem((c) => c.id == coche.id);

    try {
      await CochesService.deleteCoche(coche: coche);
    } catch (e) {
      addItem(old); 
      rethrow;
    }
  }
}