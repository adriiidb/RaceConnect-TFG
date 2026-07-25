package org.race_connect.race_connect.dto.ParticipanteCampeonatoDTO;

import jakarta.validation.constraints.NotNull;
import lombok.*;

@Data
@AllArgsConstructor
@Getter
@Setter
@ToString
@NoArgsConstructor
public class ParticipanteCampeonatoRequest {

    @NotNull
    private Long campeonatoId;

    @NotNull
    private Long jugadorId;

    @NotNull
    private Integer posicionCampeonato;

    @NotNull
    private Integer puntos;

}
