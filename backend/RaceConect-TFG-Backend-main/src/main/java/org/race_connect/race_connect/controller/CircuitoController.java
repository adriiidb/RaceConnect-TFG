package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.CircuitosDTO.CircuitoRequest;
import org.race_connect.race_connect.dto.CircuitosDTO.CircuitoResponse;
import org.race_connect.race_connect.service.CircuitoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/circuitos")
public class CircuitoController {

    @Autowired
    CircuitoService circuitoService;

    @GetMapping
    public ResponseEntity<List<CircuitoResponse>> getCircuitos(){
        return ResponseEntity.ok(circuitoService.getAll());
    }

    @GetMapping("/clubId/{clubId}")
    public ResponseEntity<List<CircuitoResponse>> getCircuitosPorIdClub(@PathVariable Long clubId){
        return ResponseEntity.ok(circuitoService.getAllByClubId(clubId));
    }

    @PostMapping("/crear")
    public ResponseEntity<CircuitoResponse> postCircuito(@RequestBody CircuitoRequest circuitoRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(circuitoService.createCircuito(circuitoRequest));
    }

    @PutMapping("/actualizar/{circuitoId}")
    public ResponseEntity<CircuitoResponse> updateCircuito(@RequestBody CircuitoRequest circuitoRequest, @PathVariable Long circuitoId){
        return ResponseEntity.ok(circuitoService.updateCircuito(circuitoRequest,circuitoId));
    }

    @DeleteMapping("/eliminar/{circuitoId}")
    public ResponseEntity<String> deleteCircuito(@PathVariable Long circuitoId){
        if (circuitoService.deleteCircuito(circuitoId)){
            return ResponseEntity.ok("Circuito eliminado correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado el circuito");
    }
}
