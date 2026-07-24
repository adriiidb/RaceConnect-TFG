import 'package:race_connect/models/club.dart';
import 'package:race_connect/services/club_service.dart';
import 'base_provider.dart';

class ClubProvider extends BaseProvider<Club> {

  
  
  
  Future<void> updateClub({
    required Club club
  }) async {
    try {
      final updated = await ClubService.updateClub(
        club: club
      );

      updateItem((c) => c.id == club.id, updated);
    } catch (e) {
      rethrow;
    }
  }
}