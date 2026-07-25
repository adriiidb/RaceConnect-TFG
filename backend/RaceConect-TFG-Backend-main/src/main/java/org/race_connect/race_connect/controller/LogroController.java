package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.LogrosDTO.LogroResponse;
import org.race_connect.race_connect.service.LogroService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/logros")
public class LogroController {

    @Autowired
    LogroService logroService;

    @GetMapping
    public ResponseEntity<List<LogroResponse>> getLogros(){
        return ResponseEntity.ok(logroService.getAll());
    }

    @GetMapping("/jugadorId/{jugadorId}")
    public ResponseEntity<List<LogroResponse>> getLogrosPorJugadorId(@PathVariable Long jugadorId){
        return ResponseEntity.ok(logroService.getAllByJugadorId(jugadorId));
    }
}
