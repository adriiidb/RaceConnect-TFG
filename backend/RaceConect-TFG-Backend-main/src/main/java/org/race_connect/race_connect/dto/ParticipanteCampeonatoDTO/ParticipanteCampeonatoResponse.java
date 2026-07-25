package org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.ParticipanteCampeonato;
import org.springframework.stereotype.Component;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class ParticipanteCampeonatoResponse {
    Long campeonatoId;
    Long jugadorId;
    Integer posicionCampeonato;
    Integer puntos;

    public ParticipanteCampeonatoResponse toResponse(ParticipanteCampeonato pc){
        return new ParticipanteCampeonatoResponse(
                pc.getCampeonatoId(),
                pc.getJugadorId(),
                pc.getPosicionCampeonato(),
                pc.getPuntos()
        );
    }

}
