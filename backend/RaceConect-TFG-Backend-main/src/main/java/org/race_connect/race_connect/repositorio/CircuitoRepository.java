package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Circuito;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Repository
public interface CircuitoRepository  extends JpaRepository<Circuito,String> {

    List<Circuito> findAll();

    List<Circuito> findAllByClubId(Long clubId);
}
