package org.race_connect.race_connect.controller;

import org.apache.coyote.Response;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoResponse;
import org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO.ParticipanteCampeonatoRequest;
import org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO.ParticipanteCampeonatoResponse;
import org.race_connect.race_connect.service.ParticipanteCampeonatoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/participantes-campeonatos")
public class ParticipanteCampeonatoController {

    @Autowired
    ParticipanteCampeonatoService participanteCampeonatoService;

    @GetMapping
    public ResponseEntity<List<ParticipanteCampeonatoResponse>> getParticipantesCampeonatos(){
        return ResponseEntity.ok(participanteCampeonatoService.getAll());
    }

    @GetMapping("/campeonato/{campeonatoId}")
    public ResponseEntity<List<ParticipanteCampeonatoResponse>> getParticipantesPorCampeonatoId(@PathVariable Long campeonatoId){
        return ResponseEntity.ok(participanteCampeonatoService.getAllByCampeoantoId(campeonatoId));
    }

    @PostMapping("/crear")
    public ResponseEntity<ParticipanteCampeonatoResponse> postParticipanteCamepeonato(@RequestBody ParticipanteCampeonatoRequest participanteCampeonatoRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(participanteCampeonatoService.createParticipanteCampeonato(participanteCampeonatoRequest));
    }

    @DeleteMapping("/eliminar/{campeonatoId}")
    public ResponseEntity<String> deleteCarrerasCampeonato(@PathVariable Long campeonatoId){
        if (participanteCampeonatoService.deleteParticipantesCampeontaoPorIdCampeonato(campeonatoId)){
            return ResponseEntity.ok("Jugadores eliminadas correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado los jugadores");
    }
}
