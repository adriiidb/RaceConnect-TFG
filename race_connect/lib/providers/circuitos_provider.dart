import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';
import 'package:race_connect/models/circuito.dart';
import 'package:race_connect/services/circuitos_service.dart';

class CircuitosProvider extends BaseProvider<Circuito> {

  
  
  
  Future<void> loadCircuitos() async {
    int idClub = 0;
    String? idClubStorage = await StorageService.read('idClub');
    idClubStorage != null ? idClub = int.parse(idClubStorage) : '';
    await load(()=> CircuitosService.getCircuitosClub(idClub)
    );
  }

  
  
  
  Future<void> createCircuito({
    required Circuito circuito
  }) async {
    try {
      final nuevo = await CircuitosService.createCircuito(
        circuito: circuito
      );

      addItem(nuevo);
    } catch (e) {
      rethrow;
    }
  }

  
  
  
  Future<void> updateCircuito({
    required Circuito circuito
  }) async {
    try {
      final updated = await CircuitosService.updateCircuito(
        circuito: circuito
      );

      updateItem((c) => c.id == circuito.id, updated);
    } catch (e) {
      rethrow;
    }
  }

  
  
  
  Future<void> deleteCircuito({
    required Circuito circuito
  }) async {
    try {
      await CircuitosService.deleteCircuito(
        circuito: circuito
      );

      removeItem((j) => j.id == circuito.id);
    } catch (e) {
      rethrow;
    }
  }
}