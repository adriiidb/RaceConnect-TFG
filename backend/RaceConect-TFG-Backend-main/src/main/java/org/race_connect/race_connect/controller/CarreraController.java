package org.race_connect.race_connect.controller;


import org.race_connect.race_connect.dto.CarrerasDTO.CarreraEstadoRequest;
import org.race_connect.race_connect.dto.CarrerasDTO.CarreraRequest;
import org.race_connect.race_connect.dto.CarrerasDTO.CarreraResponse;
import org.race_connect.race_connect.service.CarreraService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/carreras")
public class CarreraController {

    @Autowired
    CarreraService carreraService;

    @GetMapping
    public ResponseEntity<List<CarreraResponse>> getCarreras(){
        return ResponseEntity.ok(carreraService.getAll());
    }

    @GetMapping("/clubId/{clubId}")
    public ResponseEntity<List<CarreraResponse>> getCarrerasPorIdClub(@PathVariable Long clubId){
        return ResponseEntity.ok(carreraService.getAllByClubId(clubId));
    }

    @PostMapping("/crear")
    public ResponseEntity<CarreraResponse> postCarrera(@RequestBody CarreraRequest carreraRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(carreraService.createCarrera(carreraRequest));
    }

    @PutMapping("/actualizar/{carreraId}")
    public ResponseEntity<CarreraResponse> updateCircuito(@RequestBody CarreraRequest carreraRequest, @PathVariable Long carreraId){
        return ResponseEntity.ok(carreraService.updateCarrera(carreraRequest,carreraId));
    }

    @PutMapping("/cambiar-estado/{carreraId}")
    public ResponseEntity<CarreraResponse> updateEstadoCircuito(@RequestBody CarreraEstadoRequest carreraEstadoRequest, @PathVariable Long carreraId){
        return ResponseEntity.ok(carreraService.updateEstadoCarrera(carreraEstadoRequest,carreraId));
    }

    @DeleteMapping("/eliminar/{carreraId}")
    public ResponseEntity<String> deleteCarrera(@PathVariable Long carreraId){
        if (carreraService.deleteCarrera(carreraId)){
            return ResponseEntity.ok("Carrera eliminada correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado la carrera");
    }
}
