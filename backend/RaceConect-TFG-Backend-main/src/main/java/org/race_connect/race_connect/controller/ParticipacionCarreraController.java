package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.ParticipacionCarrerasDTO.ParticipacionRequest;
import org.race_connect.race_connect.dto.ParticipacionCarrerasDTO.ParticipacionResponse;
import org.race_connect.race_connect.service.ParticipacionCarreraService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/participacion-carreras")
public class ParticipacionCarreraController {

    @Autowired
    ParticipacionCarreraService participacionCarreraService;

    @GetMapping
    public ResponseEntity<List<ParticipacionResponse>> getParticipacionCarrera(){
        return ResponseEntity.ok(participacionCarreraService.getAll());
    }

    @GetMapping("/carrera/{carreraId}")
    public ResponseEntity<List<ParticipacionResponse>> getParticipacionCarreraPorCarreraId(@PathVariable Long carreraId){
        return ResponseEntity.ok(participacionCarreraService.getAllPorCarreraId(carreraId));
    }

    @PostMapping("/crear")
    public ResponseEntity<ParticipacionResponse> postParticipacionCarrera(@RequestBody ParticipacionRequest participacionRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(participacionCarreraService.createParticipacionCarrera(participacionRequest));
    }
}
