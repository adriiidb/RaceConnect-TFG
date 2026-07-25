package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.LogrosDTO.LogroResponse;
import org.race_connect.race_connect.repositorio.LogroRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class LogroService {

    @Autowired
    LogroRepository logroRepository;

    @Autowired
    LogroResponse logroResponse;

    public List<LogroResponse> getAll(){
        return logroRepository.findAll()
                .stream()
                .map(logroResponse::toResponse)
                .toList();
    }

    public List<LogroResponse> getAllByJugadorId(Long jugadorId) {
        return logroRepository.findAllByJugadorId(jugadorId)
                .stream()
                .map(logroResponse::toResponse)
                .toList();
    }
}
