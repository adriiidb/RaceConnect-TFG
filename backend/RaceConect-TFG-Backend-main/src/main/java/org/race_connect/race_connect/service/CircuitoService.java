package org.race_connect.race_connect.service;

import lombok.RequiredArgsConstructor;
import org.race_connect.race_connect.dto.CircuitosDTO.CircuitoRequest;
import org.race_connect.race_connect.dto.CircuitosDTO.CircuitoResponse;
import org.race_connect.race_connect.modelo.Circuito;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.repositorio.CircuitoRepository;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CircuitoService {

    @Autowired
    CircuitoRepository circuitoRepository;

    @Autowired
    CircuitoResponse circuitoResponse;

    @Autowired
    ClubRepository clubRepository;

    public List<CircuitoResponse> getAll() {
        return circuitoRepository.findAll()
                .stream()
                .map(circuitoResponse::toResponse)
                .toList();

    }

    public CircuitoResponse createCircuito(CircuitoRequest request){
        // 1. Buscar el club
        Club club = clubRepository.findById(String.valueOf(request.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        Circuito circuito = new Circuito();
        circuito.setClub(club);
        circuito.setNombre(request.getNombre());
        circuito.setDescripcion(request.getDescripcion());
        circuito.setLongitudMetros(request.getLongitudMetros());
        circuito.setNumCarriles(request.getNumCarriles());
        circuito.setDificultad(request.getDificultad());
        circuito.setActivo(request.getActivo());

        return circuitoResponse.toResponse(circuitoRepository.save(circuito));
    }

    public List<CircuitoResponse> getAllByClubId(Long clubId) {
        return circuitoRepository.findAllByClubId(clubId)
                .stream()
                .map(circuitoResponse::toResponse)
                .toList();
    }

    public CircuitoResponse updateCircuito(CircuitoRequest circuitoRequest, Long circuitoId) {
        Circuito circuito = circuitoRepository.findById(String.valueOf(circuitoId))
                .orElseThrow(() -> new RuntimeException("Circuito no encontrado"));

        Circuito circuitoActualizado = new Circuito();

        circuitoActualizado.setClub(circuito.getClub());
        circuitoActualizado.setId(circuito.getId());
        circuitoActualizado.setNombre(circuitoRequest.getNombre());
        circuitoActualizado.setDescripcion(circuitoRequest.getDescripcion());
        circuitoActualizado.setLongitudMetros(circuitoRequest.getLongitudMetros());
        circuitoActualizado.setNumCarriles(circuitoRequest.getNumCarriles());
        circuitoActualizado.setDificultad(circuitoRequest.getDificultad());
        circuitoActualizado.setActivo(circuitoRequest.getActivo());
        circuitoActualizado.setCreatedAt(circuito.getCreatedAt());
        circuitoActualizado.setUpdatedAt(LocalDateTime.now());

        return circuitoResponse.toResponse(circuitoRepository.save(circuitoActualizado));

    }

    public boolean deleteCircuito(Long circuitoId) {
        boolean existeCircuito = circuitoRepository.existsById(String.valueOf(circuitoId));

        if (existeCircuito){
            circuitoRepository.deleteById(String.valueOf(circuitoId));
            return true;
        }else {
            return false;
        }
    }
}
