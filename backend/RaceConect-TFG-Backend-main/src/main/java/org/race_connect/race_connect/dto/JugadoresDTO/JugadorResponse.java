package org.race_connect.race_connect.dto.JugadoresDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.Jugador;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class JugadorResponse {
    Long id;
    Long clubId;
    String nombre;
    String email;
    String avatarUrl;
    Integer victorias;
    Integer podios;
    Integer mundiales;
    Integer carreras;
    LocalDateTime fechaRegistro;



    public JugadorResponse toResponse(Jugador j) {
        return new JugadorResponse(
                j.getId(),
                j.getClub().getId(),
                j.getNombre(),
                j.getEmail(),
                j.getAvatarUrl(),
                j.getVictorias(),
                j.getPodios(),
                j.getMundiales(),
                j.getCarreras(),
                j.getFechaRegistro()
        );
    }
}