package org.race_connect.race_connect.dto.ParticipacionCarrerasDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.dto.CochesDTO.CocheResponse;
import org.race_connect.race_connect.dto.JugadoresDTO.JugadorResponse;
import org.race_connect.race_connect.modelo.ParticipacionCarrera;
import org.springframework.stereotype.Component;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class ParticipacionResponse {
    Long id;
    Long carreraId;
    JugadorResponse jugador;
    CocheResponse coche;
    Integer posicion;
    String tiempoTotal;
    String mejorVuelta;
    Integer vueltasCompletadas;
    Boolean descalificado;



    public ParticipacionResponse toResponse(ParticipacionCarrera pC){


        JugadorResponse jugadorResponse= new JugadorResponse();
        CocheResponse cocheResponse = new CocheResponse();

        return new ParticipacionResponse(
                pC.getId(),
                pC.getCarrera().getId(),
                jugadorResponse.toResponse(pC.getJugador()),
                cocheResponse.toResponse(pC.getCoche()),
                pC.getPosicion(),
                pC.getTiempoTotal(),
                pC.getMejorVuelta(),
                pC.getVueltasCompletadas(),
                pC.getDescalificado()
        );
    }


}
