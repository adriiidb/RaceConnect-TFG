package org.race_connect.race_connect.service;

import jakarta.transaction.Transactional;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoResponse;
import org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO.ParticipanteCampeonatoResponse;
import org.race_connect.race_connect.modelo.Campeonato;
import org.race_connect.race_connect.modelo.Carrera;
import org.race_connect.race_connect.modelo.CarreraCampeonato;
import org.race_connect.race_connect.repositorio.CampeonatoRepository;
import org.race_connect.race_connect.repositorio.CarreraCampeonatoRepository;
import org.race_connect.race_connect.repositorio.CarreraRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CarreraCampeonatoService {

    @Autowired
    CarreraCampeonatoRepository carreraCampeonatoRepository;

    @Autowired
    CarreraCampeonatoResponse carreraCampeonatoResponse;

    @Autowired
    CampeonatoRepository campeonatoRepository;

    @Autowired
    CarreraRepository carreraRepository;

    public List<CarreraCampeonatoResponse> getAll(){
        return carreraCampeonatoRepository.findAll()
                .stream()
                .map(carreraCampeonatoResponse::toResponse)
                .toList();
    }

    public List<CarreraCampeonatoResponse> getAllByCampeoantoId(Long campeonatoId){
        return carreraCampeonatoRepository.findByCampeonatoId(campeonatoId)
                .stream()
                .map(carreraCampeonatoResponse::toResponse)
                .toList();
    }

    public CarreraCampeonatoResponse createCarreraCampeonato(CarreraCampeonatoRequest request){
        Campeonato campeonato = campeonatoRepository.findById(String.valueOf(request.getCampeonatoId()))
                .orElseThrow(() -> new RuntimeException("Campeonato no encontrado"));

        Carrera carrera = carreraRepository.findById(String.valueOf(request.getCarreraId()))
                .orElseThrow(() -> new RuntimeException("Carrera no encontrada"));

        CarreraCampeonato carreraCampeonato = new CarreraCampeonato();
        carreraCampeonato.setCampeonatoId(campeonato.getId());
        carreraCampeonato.setCarreraId(carrera.getId());
        carreraCampeonato.setOrden(request.getOrden());

        return carreraCampeonatoResponse.toResponse(carreraCampeonatoRepository.save(carreraCampeonato));
    }

    @Transactional
    public boolean deleteCarrerasCampeontaoPorIdCampeonato(Long campeonatoId) {
        boolean existenCarreras = carreraCampeonatoRepository.existsByCampeonatoId(campeonatoId);
        System.out.println(existenCarreras);
        if (existenCarreras){
            carreraCampeonatoRepository.deleteByCampeonatoId(campeonatoId);
            return true;
        }else {
            return false;
        }
    }
}
