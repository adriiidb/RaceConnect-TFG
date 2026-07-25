package org.race_connect.race_connect.controller;

import org.race_connect.race_connect.dto.ClubesDTO.ClubRequest;
import org.race_connect.race_connect.dto.ClubesDTO.ClubResponse;
import org.race_connect.race_connect.service.ClubService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/clubes")
public class ClubController {

    @Autowired
    ClubService clubService;

    @GetMapping
    public ResponseEntity<List<ClubResponse>> getClubes(){
        return ResponseEntity.ok(clubService.getAll());
    }

    @GetMapping("/id/{clubId}")
    public ResponseEntity<ClubResponse> getClubePorId(@PathVariable Long clubId){
        return ResponseEntity.ok(clubService.getById(clubId));
    }

    @GetMapping("/firebaseUid/{firebaseUid}")
    public ResponseEntity<ClubResponse> getClubePorFirebaseUID(@PathVariable String firebaseUid){
        return ResponseEntity.ok(clubService.getByFirebaseUid(firebaseUid));
    }

    @PostMapping("/crear")
    public ResponseEntity<ClubResponse> postClub(@RequestBody ClubRequest clubRequest){
        return ResponseEntity.status(HttpStatus.CREATED).body(clubService.createClub(clubRequest));
    }

    @PutMapping("/actualizar/{clubId}")
    public ResponseEntity<ClubResponse> putClub(@RequestBody ClubRequest clubRequest, @PathVariable Long clubId){
        return ResponseEntity.ok(clubService.updateClub(clubRequest,clubId));
    }

    @DeleteMapping("/eliminar/{clubId}")
    public ResponseEntity<String> deleteClub(@PathVariable Long clubId){
        if (clubService.deleteClub(clubId)){
            return ResponseEntity.ok("Club eliminado correctamente");
        }
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No se ha encontrado el club ");
    }

}
