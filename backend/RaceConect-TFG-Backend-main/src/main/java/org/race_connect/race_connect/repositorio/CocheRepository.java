package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Coche;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CocheRepository extends JpaRepository<Coche,String> {

    List<Coche> findAll();

    List<Coche> findAllByClubId(Long clubId);
}
