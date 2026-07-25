package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.ClubesDTO.ClubRequest;
import org.race_connect.race_connect.dto.ClubesDTO.ClubResponse;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class ClubService {

    @Autowired
    ClubRepository clubRepository;

    @Autowired
    ClubResponse clubResponse;

    public List<ClubResponse> getAll(){
        return clubRepository.findAll()
                .stream()
                .map(clubResponse::toResponse)
                .toList();
    }


    public ClubResponse createClub(ClubRequest request) {
        Club club = new Club();
        club.setNombre(request.getNombre());
        club.setDescripcion(request.getDescripcion());
        club.setLogoUrl(request.getLogoUrl());
        club.setConfiguracionJson(request.getConfiguracionJson());
        club.setFirebaseUid(request.getFirebaseUid());
        return clubResponse.toResponse(clubRepository.save(club));
    }

    public ClubResponse updateClub(ClubRequest clubRequest, Long clubId) {
        Club club = clubRepository.findById(String.valueOf(clubId))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        Club clubActualizado = new Club();
        clubActualizado.setId(club.getId());
        clubActualizado.setNombre(clubRequest.getNombre());
        clubActualizado.setDescripcion(clubRequest.getDescripcion());
        clubActualizado.setLogoUrl(clubRequest.getLogoUrl());
        clubActualizado.setConfiguracionJson(clubRequest.getConfiguracionJson());
        clubActualizado.setFirebaseUid(club.getFirebaseUid());
        clubActualizado.setFechaCreacion(club.getFechaCreacion());
        clubActualizado.setCreatedAt(club.getCreatedAt());
        clubActualizado.setUpdatedAt(LocalDateTime.now());

        return clubResponse.toResponse(clubRepository.save(clubActualizado));
    }

    public boolean deleteClub(Long clubId) {
        boolean existeClub = clubRepository.existsById(String.valueOf(clubId));

        if (existeClub){
            clubRepository.deleteById(String.valueOf(clubId));
            return true;
        }else {
            return false;
        }
    }

    public ClubResponse getById(Long clubId) {
        return clubResponse.toResponse(clubRepository.findClubById(clubId));
    }

    public ClubResponse getByFirebaseUid(String firebaseUid) {
        return clubResponse.toResponse(clubRepository.findClubByFirebaseUid(firebaseUid));
    }
}
