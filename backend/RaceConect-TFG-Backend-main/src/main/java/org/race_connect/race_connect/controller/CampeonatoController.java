package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.CampeonatosDTO.CampeonatoRequest;
import org.race_connect.race_connect.dto.CampeonatosDTO.CampeonatoResponse;
import org.race_connect.race_connect.service.CampeonatoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/campeonatos")
public class CampeonatoController {

    @Autowired
    CampeonatoService campeonatoService;

    @GetMapping
    public ResponseEntity<List<CampeonatoResponse>> getCampeonatos(){
        return ResponseEntity.ok(campeonatoService.getAll());
    }

    @GetMapping("/clubId/{clubId}")
    public ResponseEntity<List<CampeonatoResponse>> getCampeonatosPorIdClub(@PathVariable Long clubId){
        return ResponseEntity.ok(campeonatoService.getAllByClubId(clubId));
    }

    @PostMapping("/crear")
    public ResponseEntity<CampeonatoResponse> postCampeonato(@RequestBody CampeonatoRequest campeonatoRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(campeonatoService.createCameponato(campeonatoRequest));
    }

    @PutMapping("/actualizar/{campeonatoId}")
    public ResponseEntity<CampeonatoResponse> putCampeonato(@RequestBody CampeonatoRequest campeonatoRequest, @PathVariable Long campeonatoId){
        return ResponseEntity.ok(campeonatoService.updateCampeonato(campeonatoRequest,campeonatoId));
    }

    @DeleteMapping("/eliminar/{campeonatoId}")
    public ResponseEntity<String> deleteCampeonato(@PathVariable Long campeonatoId){
        if (campeonatoService.deleteCampeonato(campeonatoId)){
            return ResponseEntity.ok("Campeonato eliminado correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado el campeonato");
    }
}
