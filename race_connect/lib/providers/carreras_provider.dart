import 'package:race_connect/models/carrera.dart';
import 'package:race_connect/services/carreras_service.dart';
import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';

class CarrerasProvider extends BaseProvider<Carrera> {

  
  Future<void> loadCarreras() async {
    int idClub = 0;
    String? idClubStorage = await StorageService.read('idClub');
    idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
    await load(()=> CarrerasService.getCarrerasClub(idClub)
    );
  }

  
  Future<void> createCarreras({
    required Carrera carrera,
  }) async {
    final nuevo = await CarrerasService.createCarrera(carrera: carrera);

    addItem(nuevo);
  }

  
  
  
  Future<void> updateCarrera({
    required Carrera carrera,
  }) async {
    final updated = await CarrerasService.updateCarrera(
      carrera: carrera,
    );

    updateItem((c) => c.id == carrera.id, updated);
  }

  
  Future<void> deleteCarrera(Carrera carrera) async {
    final old = findOne((c) => c.id == carrera.id);
    if (old == null) return;

    removeItem((c) => c.id == carrera.id);

    try {
      await CarrerasService.deleteCarrera(carrera);
    } catch (e) {
      addItem(old); 
      rethrow;
    }
  }
}