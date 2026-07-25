package org.race_connect.race_connect.dto.CarrerasCampeonatoDTO;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.*;

@Data
@AllArgsConstructor
@Getter
@Setter
@ToString
@NoArgsConstructor
public class CarreraCampeonatoRequest {

    @NotNull
    private Long campeonatoId;

    @NotNull
    private Long carreraId;

    @Min(1)
    private Integer orden;
}
