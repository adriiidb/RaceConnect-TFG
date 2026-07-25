package org.race_connect.race_connect.service;

import jakarta.transaction.Transactional;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoResponse;
import org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO.ParticipanteCampeonatoRequest;
import org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO.ParticipanteCampeonatoResponse;
import org.race_connect.race_connect.modelo.*;
import org.race_connect.race_connect.repositorio.CampeonatoRepository;
import org.race_connect.race_connect.repositorio.JugadorRepository;
import org.race_connect.race_connect.repositorio.ParticipanteCampeonatoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ParticipanteCampeonatoService {

    @Autowired
    ParticipanteCampeonatoRepository participanteCampeonatoRepository;

    @Autowired
    ParticipanteCampeonatoResponse participanteCampeonatoResponse;

    @Autowired
    CampeonatoRepository campeonatoRepository;

    @Autowired
    JugadorRepository jugadorRepository;

    public List<ParticipanteCampeonatoResponse> getAll(){
        return participanteCampeonatoRepository.findAll()
                .stream()
                .map(participanteCampeonatoResponse::toResponse)
                .toList();
    }

    public List<ParticipanteCampeonatoResponse> getAllByCampeoantoId(Long campeonatoId){
        return participanteCampeonatoRepository.findByCampeonatoId(campeonatoId)
                .stream()
                .map(participanteCampeonatoResponse::toResponse)
                .toList();
    }

    public ParticipanteCampeonatoResponse createParticipanteCampeonato(ParticipanteCampeonatoRequest request){
        Campeonato campeonato = campeonatoRepository.findById(String.valueOf(request.getCampeonatoId()))
                .orElseThrow(() -> new RuntimeException("Campeonato no encontrado"));

        Jugador jugdaor = jugadorRepository.findById(String.valueOf(request.getJugadorId()))
                .orElseThrow(() -> new RuntimeException("Jugador no encontrado"));
        ParticipanteCampeonato participanteCampeonato = new ParticipanteCampeonato();
        participanteCampeonato.setCampeonatoId(campeonato.getId());
        participanteCampeonato.setJugadorId(jugdaor.getId());
        participanteCampeonato.setPosicionCampeonato(request.getPosicionCampeonato());
        participanteCampeonato.setPuntos(request.getPuntos());

        return participanteCampeonatoResponse.toResponse(participanteCampeonatoRepository.save(participanteCampeonato));
    }

    @Transactional
    public boolean deleteParticipantesCampeontaoPorIdCampeonato(Long campeonatoId) {
        boolean existenJugadores = participanteCampeonatoRepository.existsByCampeonatoId(campeonatoId);
        System.out.println(existenJugadores);
        if (existenJugadores){
            participanteCampeonatoRepository.deleteByCampeonatoId(campeonatoId);
            return true;
        }else {
            return false;
        }
    }

}
