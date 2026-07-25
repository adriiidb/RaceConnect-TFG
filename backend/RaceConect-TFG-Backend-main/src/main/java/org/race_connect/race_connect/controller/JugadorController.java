package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.JugadoresDTO.JugadorRequest;
import org.race_connect.race_connect.dto.JugadoresDTO.JugadorResponse;
import org.race_connect.race_connect.service.JugadorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/jugadores")
public class JugadorController {

    @Autowired
    JugadorService jugadorService;
    @Autowired
    private JugadorResponse jugadorResponse;


    @GetMapping
    public ResponseEntity<List<JugadorResponse>> getJugadores(){
        return ResponseEntity.ok(jugadorService.getAll());
    }


    @GetMapping("/clubId/{clubId}")
    public ResponseEntity<List<JugadorResponse>> getJugadoresPorIdClub(@PathVariable Long clubId){
        return ResponseEntity.ok(jugadorService.getAllByClubId(clubId));
    }

    @PostMapping("/crear")
    public ResponseEntity<JugadorResponse> postJugador(@RequestBody JugadorRequest jugadorRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(jugadorService.createJugador(jugadorRequest));
    }

    @PutMapping("/actualizar/{jugadorId}")
    public ResponseEntity<JugadorResponse> putJugador(@RequestBody JugadorRequest jugadorRequest, @PathVariable Long jugadorId){
        return ResponseEntity.ok(jugadorService.updateJugador(jugadorRequest,jugadorId));
    }

    @DeleteMapping("/eliminar/{jugadorId}")
    public ResponseEntity<String> deleteJugador(@PathVariable Long jugadorId){
        if (jugadorService.deleteJugador(jugadorId)){
            return ResponseEntity.ok("Jugador eliminado correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado el jugador");
    }
}
