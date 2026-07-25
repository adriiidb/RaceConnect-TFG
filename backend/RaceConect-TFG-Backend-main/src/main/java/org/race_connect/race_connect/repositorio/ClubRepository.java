package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Club;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ClubRepository extends JpaRepository<Club,String> {

    List<Club> findAll();

    Club findClubById(Long clubId);

    Club findClubByFirebaseUid(String firebaseUid);
}
