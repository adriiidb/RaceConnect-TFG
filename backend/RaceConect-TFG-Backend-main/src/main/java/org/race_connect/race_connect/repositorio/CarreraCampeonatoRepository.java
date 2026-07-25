package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.CarreraCampeonato;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.List;

@Repository
public interface CarreraCampeonatoRepository extends JpaRepository<CarreraCampeonato,String> {

    List<CarreraCampeonato> findAll();

    List<CarreraCampeonato> findByCampeonatoId(Long campeonatoId);

    void deleteByCampeonatoId(Long id);


    boolean existsByCampeonatoId(Long campeonatoId);
}
