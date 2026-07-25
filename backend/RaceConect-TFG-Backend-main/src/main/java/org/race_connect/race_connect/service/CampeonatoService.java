package org.race_connect.race_connect.service;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityNotFoundException;
import jakarta.persistence.PersistenceContext;
import jakarta.transaction.Transactional;
import org.race_connect.race_connect.dto.CampeonatosDTO.CampeonatoRequest;
import org.race_connect.race_connect.dto.CampeonatosDTO.CampeonatoResponse;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;
import org.race_connect.race_connect.modelo.Campeonato;
import org.race_connect.race_connect.modelo.Carrera;
import org.race_connect.race_connect.modelo.CarreraCampeonato;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.modelo.enums.EstadoCampeonato;
import org.race_connect.race_connect.repositorio.CampeonatoRepository;
import org.race_connect.race_connect.repositorio.CarreraCampeonatoRepository;
import org.race_connect.race_connect.repositorio.CarreraRepository;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;



@Service
public class CampeonatoService {

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    CampeonatoRepository campeonatoRepository;

    @Autowired
    CampeonatoResponse campeonatoResponse;

    @Autowired
    ClubRepository clubRepository;

    @Autowired
    CarreraCampeonatoRepository carreraCampeonatoRepository;

    @Autowired
    CarreraRepository carreraRepository;

    public List<CampeonatoResponse> getAll(){
        return campeonatoRepository.findAll()
                .stream()
                .map(campeonatoResponse::toResponse)
                .toList();
    }

    public CampeonatoResponse createCameponato(CampeonatoRequest request){
        Club club = clubRepository.findById(String.valueOf(request.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        Campeonato campeonato = new Campeonato();
        campeonato.setClub(club);
        campeonato.setNombre(request.getNombre());
        campeonato.setDescripcion(request.getDescripcion());
        campeonato.setFechaInicio(request.getFechaInicio());
        campeonato.setFechaFin(request.getFechaFin());
        campeonato.setEstado(EstadoCampeonato.valueOf(request.getEstado()));
        campeonato.setReglasPuntuacion(request.getReglasPuntuacion());

        Campeonato campeonatoGuardado = campeonatoRepository.save(campeonato);


        if (request.getCarreras() != null && !request.getCarreras().isEmpty()) {
            for (CarreraCampeonatoRequest cc : request.getCarreras()) {
                CarreraCampeonato carreraCampeonato = new CarreraCampeonato();
                carreraCampeonato.setCampeonatoId(campeonato.getId());
                carreraCampeonato.setCarreraId(cc.getCarreraId());
                carreraCampeonato.setOrden(cc.getOrden());
                carreraCampeonatoRepository.save(carreraCampeonato);
            }
        }

        return campeonatoResponse.toResponse(campeonatoGuardado);
    }

    public List<CampeonatoResponse> getAllByClubId(Long clubId) {
        return campeonatoRepository.findAllByClubId(clubId)
                .stream()
                .map(campeonatoResponse::toResponse)
                .toList();
    }

    @Transactional
    public CampeonatoResponse updateCampeonato(CampeonatoRequest campeonatoRequest, Long campeonatoId) {
        Campeonato campeonato = campeonatoRepository.findById(String.valueOf(campeonatoId))
                .orElseThrow(() -> new RuntimeException("Campeonato no encontrado"));

        // Validar que el club existe
        Club club = clubRepository.findById(String.valueOf(campeonatoRequest.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        campeonato.setClub(club);
        campeonato.setNombre(campeonatoRequest.getNombre());
        campeonato.setDescripcion(campeonatoRequest.getDescripcion());
        campeonato.setFechaInicio(campeonatoRequest.getFechaInicio());
        campeonato.setFechaFin(campeonatoRequest.getFechaFin());
        campeonato.setEstado(EstadoCampeonato.valueOf(campeonatoRequest.getEstado()));
        campeonato.setReglasPuntuacion(campeonatoRequest.getReglasPuntuacion());

        // Actualizar carreras asociadas si vienen en el request
        if (campeonatoRequest.getCarreras() != null) {
            // Borrar las relaciones anteriores y recrearlas
            carreraCampeonatoRepository.deleteByCampeonatoId(campeonatoId);

            List<CarreraCampeonato> nuevasCarreras = campeonatoRequest.getCarreras().stream()
                    .map(cc -> {
                        Carrera carrera = carreraRepository.findById(String.valueOf(cc.getCarreraId()))
                                .orElseThrow(() -> new EntityNotFoundException("Carrera no encontrada"));
                        CarreraCampeonato rel = new CarreraCampeonato();
                        rel.setCampeonatoId(campeonato.getId());
                        rel.setCarreraId(carrera.getId());
                        rel.setOrden(cc.getOrden());
                        return rel;
                    }).toList();

            carreraCampeonatoRepository.saveAll(nuevasCarreras);

        }

        entityManager.flush();
        entityManager.refresh(campeonato);

        return campeonatoResponse.toResponse(campeonato);
    }

    public boolean deleteCampeonato(Long campeonatoId) {
        boolean existeCampeonato = campeonatoRepository.existsById(String.valueOf(campeonatoId));

        if (existeCampeonato){
            campeonatoRepository.deleteById(String.valueOf(campeonatoId));
            return true;
        }else {
            return false;
        }
    }

}
