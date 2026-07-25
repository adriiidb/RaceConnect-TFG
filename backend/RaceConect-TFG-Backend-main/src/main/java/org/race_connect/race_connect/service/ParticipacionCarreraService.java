package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.ParticipacionCarrerasDTO.ParticipacionRequest;
import org.race_connect.race_connect.dto.ParticipacionCarrerasDTO.ParticipacionResponse;
import org.race_connect.race_connect.modelo.*;
import org.race_connect.race_connect.repositorio.CarreraRepository;
import org.race_connect.race_connect.repositorio.CocheRepository;
import org.race_connect.race_connect.repositorio.JugadorRepository;
import org.race_connect.race_connect.repositorio.ParticipacionCarreraRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class ParticipacionCarreraService {

    @Autowired
    ParticipacionCarreraRepository participacionCarreraRepository;

    @Autowired
    ParticipacionResponse participacionResponse;

    @Autowired
    JugadorRepository jugadorRepository;

    @Autowired
    CocheRepository cocheRepository;

    @Autowired
    CarreraRepository carreraRepository;

    public List<ParticipacionResponse> getAll(){
        return participacionCarreraRepository.findAll()
                .stream()
                .map(participacionResponse::toResponse)
                .toList();
    }

    public List<ParticipacionResponse> getAllPorCarreraId(Long carreraId){
        return participacionCarreraRepository.findByCarreraId(carreraId)
                .stream()
                .map(participacionResponse::toResponse)
                .toList();
    }

    public ParticipacionResponse createParticipacionCarrera(ParticipacionRequest request){
        // 1. Buscar el jugador
        Jugador jugador = jugadorRepository.findById(String.valueOf(request.getJugadorId()))
                .orElseThrow(() -> new RuntimeException("Jugador no encontrado"));

        // 2. Buscar el coche
        Coche coche = cocheRepository.findById(String.valueOf(request.getCocheId()))
                .orElseThrow(() -> new RuntimeException("Coche no encontrado"));

        // 3. Buscar la carrera
        Carrera carrera = carreraRepository.findById(String.valueOf(request.getCarreraId()))
                .orElseThrow(() -> new RuntimeException("Coche no encontrado"));

        ParticipacionCarrera participacionCarrera = new ParticipacionCarrera();
        participacionCarrera.setJugador(jugador);
        participacionCarrera.setCoche(coche);
        participacionCarrera.setCarrera(carrera);
        participacionCarrera.setPosicion(request.getPosicion());
        participacionCarrera.setTiempoTotal(request.getTiempoTotal());
        participacionCarrera.setMejorVuelta(request.getMejorVuelta());
        participacionCarrera.setVueltasCompletadas(request.getVueltasCompletadas());
        participacionCarrera.setDescalificado(request.getDescalificado());
        participacionCarrera.setNotas(request.getNotas());

        System.out.println(request.getTiempoTotal());
        System.out.println(request.getMejorVuelta());

        return participacionResponse.toResponse(participacionCarreraRepository.save(participacionCarrera));
    }
}
