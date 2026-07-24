package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ParticipacionResponse {
    Long id;
    Long carreraId;
    JugadorResponse jugador;
    CocheResponse coche;
    Integer posicion;
    LocalTime mejorVuelta;
    Integer vueltasCompletadas;
    Boolean descalificado;
}
