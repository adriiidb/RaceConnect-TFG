package org.race_connect.race_connect.dto;


import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ParticipacionRequest {
    @NotNull
    Long jugadorId;
    @NotNull Long cocheId;
    @Min(1) Integer posicion;
    LocalTime tiempoTotal;
    LocalTime mejorVuelta;
    @Min(0) Integer vueltasCompletadas;
    Boolean descalificado;
    String notas;
}


