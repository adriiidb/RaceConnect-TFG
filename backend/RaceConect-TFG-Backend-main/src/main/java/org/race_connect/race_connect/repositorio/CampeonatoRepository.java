package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Campeonato;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CampeonatoRepository extends JpaRepository<Campeonato,String> {

    List<Campeonato> findAll();

    List<Campeonato> findAllByClubId(Long clubId);

}
