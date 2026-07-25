package org.race_connect.race_connect.repositorio;

import org.race_connect.race_connect.modelo.Carrera;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CarreraRepository extends JpaRepository<Carrera,String> {

    List<Carrera> findAll();

    List<Carrera> findAllByClubId(Long clubId);

}
