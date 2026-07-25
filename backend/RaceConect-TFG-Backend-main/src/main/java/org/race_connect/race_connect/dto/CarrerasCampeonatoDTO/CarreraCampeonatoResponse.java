package org.race_connect.race_connect.dto.CarrerasCampeonatoDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.CarreraCampeonato;
import org.springframework.stereotype.Component;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class CarreraCampeonatoResponse {
    Long campeonatoId;
    Long carreraId;
    Integer orden;

    public CarreraCampeonatoResponse toResponse(CarreraCampeonato cc){
        return new CarreraCampeonatoResponse(
                cc.getCampeonatoId(),
                cc.getCarreraId(),
                cc.getOrden()
        );
    }
}
