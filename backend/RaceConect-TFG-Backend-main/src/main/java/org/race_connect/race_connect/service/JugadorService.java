package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.JugadoresDTO.JugadorRequest;
import org.race_connect.race_connect.dto.JugadoresDTO.JugadorResponse;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.modelo.Jugador;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.race_connect.race_connect.repositorio.JugadorRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class JugadorService {

    @Autowired
    JugadorRepository jugadorRepository;

    @Autowired
    JugadorResponse jugadorResponse;

    @Autowired
    ClubRepository clubRepository;

    public List<JugadorResponse> getAll(){

        return jugadorRepository.findAll()
                .stream()
                .map(jugadorResponse::toResponse)
                .toList();
    }

    public JugadorResponse createJugador(JugadorRequest request){
        // 1. Buscar el club
        Club club = clubRepository.findById(String.valueOf(request.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        // 2. Construir la entidad
        Jugador jugador = new Jugador();
        jugador.setClub(club);
        jugador.setNombre(request.getNombre());
        jugador.setEmail(request.getEmail());
        jugador.setAvatarUrl(request.getAvatarUrl());
        // fechaRegistro y createdAt los pone el @PrePersist automáticamente

        // 3. Guardar y devolver como DTO
        return jugadorResponse.toResponse(jugadorRepository.save(jugador));
    }


    public List<JugadorResponse> getAllByClubId(Long clubId) {
        return jugadorRepository.findAllByClubId(clubId)
                .stream()
                .map(jugadorResponse::toResponse)
                .toList();
    }

    public JugadorResponse updateJugador(JugadorRequest jugadorRequest, Long jugadorId) {
        Jugador jugador = jugadorRepository.findById(String.valueOf(jugadorId))
                .orElseThrow(() -> new RuntimeException("Jugador no encontrado"));

        Jugador jugadorActualizado = new Jugador();
        jugadorActualizado.setId(jugador.getId());
        jugadorActualizado.setClub(jugador.getClub());
        jugadorActualizado.setNombre(jugadorRequest.getNombre());
        jugadorActualizado.setEmail(jugadorRequest.getEmail());
        jugadorActualizado.setAvatarUrl(jugadorRequest.getAvatarUrl());
        jugadorActualizado.setFechaRegistro(jugador.getFechaRegistro());
        jugadorActualizado.setVictorias(jugador.getVictorias());
        jugadorActualizado.setCarreras(jugador.getCarreras());
        jugadorActualizado.setCreatedAt(jugador.getCreatedAt());
        jugadorActualizado.setUpdatedAt(LocalDateTime.now());

        return jugadorResponse.toResponse(jugadorRepository.save(jugadorActualizado));
    }

    public boolean deleteJugador(Long jugadorId) {
        boolean existeJugador = jugadorRepository.existsById(String.valueOf(jugadorId));

        if (existeJugador){
            jugadorRepository.deleteById(String.valueOf(jugadorId));
            return true;
        }else {
            return false;
        }
    }
}
