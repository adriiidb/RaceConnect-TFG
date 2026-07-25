package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoResponse;
import org.race_connect.race_connect.service.CarreraCampeonatoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/carreras-campeonatos")
public class CarreraCampeonatoController {

    @Autowired
    CarreraCampeonatoService carreraCampeonatoService;

    @GetMapping
    public ResponseEntity<List<CarreraCampeonatoResponse>> getCarrerasCampeonatos(){
        return ResponseEntity.ok(carreraCampeonatoService.getAll());
    }

    @GetMapping("/campeonato/{campeonatoId}")
    public ResponseEntity<List<CarreraCampeonatoResponse>> getCarrerasCampoenatosPorCampeonatoId(@PathVariable Long campeonatoId){
        return ResponseEntity.ok(carreraCampeonatoService.getAllByCampeoantoId(campeonatoId));
    }

    @PostMapping("/crear")
    public ResponseEntity<CarreraCampeonatoResponse> postCarreraCamepeonato(@RequestBody CarreraCampeonatoRequest carreraCampeonatoRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(carreraCampeonatoService.createCarreraCampeonato(carreraCampeonatoRequest));
    }

    @DeleteMapping("/eliminar/{campeonatoId}")
    public ResponseEntity<String> deleteCarrerasCampeonato(@PathVariable Long campeonatoId){
        if (carreraCampeonatoService.deleteCarrerasCampeontaoPorIdCampeonato(campeonatoId)){
            return ResponseEntity.ok("Carreras eliminadas correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado las carreras");
    }
}
