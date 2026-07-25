package org.race_connect.race_connect.dto.ParticipacionCarrerasDTO;


import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ParticipacionRequest {
    @NotNull
    Long jugadorId;
    @NotNull
    Long cocheId;
    @NotNull
    Long carreraId;
    @Min(1) Integer posicion;
    String tiempoTotal;
    String mejorVuelta;
    @Min(0) Integer vueltasCompletadas;
    Boolean descalificado;
    String notas;
}


