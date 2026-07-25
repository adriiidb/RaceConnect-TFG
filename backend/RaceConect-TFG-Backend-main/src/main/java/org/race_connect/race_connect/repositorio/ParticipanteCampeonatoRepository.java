package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.CarreraCampeonato;
import org.race_connect.race_connect.modelo.ParticipanteCampeonato;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ParticipanteCampeonatoRepository extends JpaRepository<ParticipanteCampeonato,String> {

    List<ParticipanteCampeonato> findAll();

    List<ParticipanteCampeonato> findByCampeonatoId(Long campeonatoId);

    void deleteByCampeonatoId(Long id);

    boolean existsByCampeonatoId(Long campeonatoId);
}
