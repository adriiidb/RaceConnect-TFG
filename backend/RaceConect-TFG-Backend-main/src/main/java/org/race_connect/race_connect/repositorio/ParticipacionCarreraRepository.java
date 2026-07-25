package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.ParticipacionCarrera;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ParticipacionCarreraRepository extends JpaRepository<ParticipacionCarrera,String> {

    List<ParticipacionCarrera> findAll();

    List<ParticipacionCarrera> findByCarreraId(Long carreraId);
}
