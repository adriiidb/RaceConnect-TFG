package org.race_connect.race_connect.service;

import org.race_connect.race_connect.dto.CochesDTO.CocheRequest;
import org.race_connect.race_connect.dto.CochesDTO.CocheResponse;
import org.race_connect.race_connect.modelo.Club;
import org.race_connect.race_connect.modelo.Coche;
import org.race_connect.race_connect.repositorio.ClubRepository;
import org.race_connect.race_connect.repositorio.CocheRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class CocheService {

    @Autowired
    CocheRepository cocheRepository;

    @Autowired
    CocheResponse cocheResponse;

    @Autowired
    ClubRepository clubRepository;

    public List<CocheResponse> getAll(){
        return cocheRepository.findAll()
                .stream()
                .map(cocheResponse::toResponse)
                .toList();
    }

    public CocheResponse createCoche(CocheRequest request){
        // 1. Buscar el club
        Club club = clubRepository.findById(String.valueOf(request.getClubId()))
                .orElseThrow(() -> new RuntimeException("Club no encontrado"));

        Coche coche = new Coche();
        coche.setClub(club);
        coche.setMarca(request.getMarca());
        coche.setModelo(request.getModelo());
        coche.setNumero(request.getNumero());
        coche.setColor(request.getColor());
        coche.setCaracteristicas(request.getCaracteristicas());
        coche.setIconoUrl(request.getIconoUrl());

        return cocheResponse.toResponse(cocheRepository.save(coche));
    }

    public List<CocheResponse> getAllByClubId(Long clubId) {
        return cocheRepository.findAllByClubId(clubId)
                .stream()
                .map(cocheResponse::toResponse)
                .toList();
    }

    public CocheResponse updateCoche(CocheRequest cocheRequest, Long cocheId) {
        Coche coche = cocheRepository.findById(String.valueOf(cocheId))
                .orElseThrow(() -> new RuntimeException("Coche no encontrado"));

        Coche cocheActualizado = new Coche();
        cocheActualizado.setId(coche.getId());
        cocheActualizado.setClub(coche.getClub());
        cocheActualizado.setMarca(cocheRequest.getMarca());
        cocheActualizado.setModelo(cocheRequest.getModelo());
        cocheActualizado.setNumero(cocheRequest.getNumero());
        cocheActualizado.setColor(cocheRequest.getColor());
        cocheActualizado.setCaracteristicas(cocheRequest.getCaracteristicas());
        cocheActualizado.setCreatedAt(coche.getCreatedAt());
        cocheActualizado.setUpdatedAt(LocalDateTime.now());
        cocheActualizado.setIconoUrl(cocheRequest.getIconoUrl());

        return cocheResponse.toResponse(cocheRepository.save(cocheActualizado));
    }

    public boolean deleteCoche(Long cocheId) {
        boolean existeCoche = cocheRepository.existsById(String.valueOf(cocheId));

        if (existeCoche){
            cocheRepository.deleteById(String.valueOf(cocheId));
            return true;
        }else {
            return false;
        }
    }


}
