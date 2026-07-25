package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Logro;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LogroRepository extends JpaRepository<Logro,String> {

    List<Logro> findAll();

    List<Logro> findAllByJugadorId(Long jugadorId);
}
