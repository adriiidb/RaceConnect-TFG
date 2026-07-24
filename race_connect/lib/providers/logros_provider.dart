import 'package:race_connect/models/logro.dart';
import 'package:race_connect/services/logro_service.dart';
import 'package:race_connect/services/storage_service.dart';
import 'base_provider.dart';

class LogrosProvider extends BaseProvider<Logro> {

  
  Future<void> loadLogros() async {
    int idJugador = 0;
    String? idJugadorStore = await StorageService.read('jugador_id');
    idJugadorStore != null ? idJugador = int.parse(idJugadorStore) : '';
    await load(()=> LogrosService.getLogrosByJugador(idJugador)
    );
  }
}