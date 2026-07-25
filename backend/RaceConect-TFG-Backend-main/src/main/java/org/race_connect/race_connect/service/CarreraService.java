package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.CarrerasDTO.CarreraEstadoRequest;
import org.race_connect.race_connect.dto.CarrerasDTO.CarreraRequest;
import org.race_connect.race_connect.dto.CarrerasDTO.CarreraResponse;
import org.race_connect.race_connect.modelo.Carrera;
import org.race_connect.race_connect.modelo.Circuito;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.repositorio.CarreraRepository;
import org.race_connect.race_connect.repositorio.CircuitoRepository;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class CarreraService {

    @Autowired
    CarreraRepository carreraRepository;

    @Autowired
    CarreraResponse carreraResponse;

    @Autowired
    ClubRepository clubRepository;

    @Autowired
    CircuitoRepository circuitoRepository;

    public List<CarreraResponse> getAll(){
        return carreraRepository.findAll()
                .stream()
                .map(carreraResponse::toResponse)
                .toList();
    }

    public CarreraResponse createCarrera(CarreraRequest request){
        // 1. Buscar el club
        Club club = clubRepository.findById(String.valueOf(request.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        // 2. Buscar el circuito
        Circuito circuito = circuitoRepository.findById(String.valueOf(request.getCircuitoId()))
                .orElseThrow(() -> new RuntimeException("Circuito no encontrado"));

        Carrera carrera = new Carrera();
        carrera.setClub(club);
        carrera.setCircuito(circuito);
        carrera.setNombre(request.getNombre());
        carrera.setFecha(request.getFecha());
        carrera.setTipo(request.getTipo());
        carrera.setNumVueltas(request.getNumVueltas());
        carrera.setObservaciones(request.getObservaciones());

        return carreraResponse.toResponse(carreraRepository.save(carrera));
    }

    public List<CarreraResponse> getAllByClubId(Long clubId) {
        return carreraRepository.findAllByClubId(clubId)
                .stream()
                .map(carreraResponse::toResponse)
                .toList();
    }

    // ⚠️  En esta función no se cambia el estado de la carrera ⚠️
    public CarreraResponse updateCarrera(CarreraRequest carreraRequest, Long carreraId) {
        Carrera carrera = carreraRepository.findById(String.valueOf(carreraId))
                .orElseThrow(() -> new RuntimeException("Carrera no encontrado"));

        Circuito circuito = circuitoRepository.findById(String.valueOf(carreraRequest.getCircuitoId()))
                .orElseThrow(() -> new RuntimeException("Circuito no encontrado"));

        Carrera carreraActualizada = new Carrera();

        carreraActualizada.setClub(carrera.getClub());
        carreraActualizada.setId(carrera.getId());
        carreraActualizada.setCircuito(circuito);
        carreraActualizada.setNombre(carreraRequest.getNombre());
        carreraActualizada.setFecha(carreraRequest.getFecha());
        carreraActualizada.setTipo(carreraRequest.getTipo());
        carreraActualizada.setNumVueltas(carreraRequest.getNumVueltas());
        carreraActualizada.setObservaciones(carreraRequest.getObservaciones());
        carreraActualizada.setEstado(carrera.getEstado());
        carreraActualizada.setCreatedAt(carrera.getCreatedAt());
        carreraActualizada.setUpdatedAt(LocalDateTime.now());

        return carreraResponse.toResponse(carreraRepository.save(carreraActualizada));
    }



    public CarreraResponse updateEstadoCarrera(CarreraEstadoRequest carreraEstadoRequest, Long carreraId) {
        Carrera carrera = carreraRepository.findById(String.valueOf(carreraId))
                .orElseThrow(() -> new RuntimeException("Carrera no encontrado"));

        carrera.setEstado(carreraEstadoRequest.getEstadoCarrera());

        return carreraResponse.toResponse(carreraRepository.save(carrera));
    }



    public boolean deleteCarrera(Long carreraId) {
        boolean existeCarrera = carreraRepository.existsById(String.valueOf(carreraId));

        if (existeCarrera){
            carreraRepository.deleteById(String.valueOf(carreraId));
            return true;
        }else {
            return false;
        }
    }
}
