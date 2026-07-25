package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.CochesDTO.CocheRequest;
import org.race_connect.race_connect.dto.CochesDTO.CocheResponse;
import org.race_connect.race_connect.service.CocheService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/coches")
public class CocheController {

    @Autowired
    CocheService cocheService;

    @GetMapping
    public ResponseEntity<List<CocheResponse>> getCoches(){
        return ResponseEntity.ok(cocheService.getAll());
    }

    @GetMapping("/clubId/{clubId}")
    public ResponseEntity<List<CocheResponse>> getCochesPorIdClub(@PathVariable Long clubId){
        return ResponseEntity.ok(cocheService.getAllByClubId(clubId));
    }

    @PostMapping("/crear")
    public ResponseEntity<CocheResponse> postCoche(@RequestBody CocheRequest cocheRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(cocheService.createCoche(cocheRequest));
    }

    @PutMapping("/actualizar/{cocheId}")
    public ResponseEntity<CocheResponse> putCoche(@RequestBody CocheRequest cocheRequest, @PathVariable Long cocheId){
        return ResponseEntity.ok(cocheService.updateCoche(cocheRequest,cocheId));
    }

    @DeleteMapping("/eliminar/{cocheId}")
    public ResponseEntity<String> deleteCoche(@PathVariable Long cocheId){
        if (cocheService.deleteCoche(cocheId)){
            return ResponseEntity.ok("Coche eliminado correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado el coche");
    }
}
