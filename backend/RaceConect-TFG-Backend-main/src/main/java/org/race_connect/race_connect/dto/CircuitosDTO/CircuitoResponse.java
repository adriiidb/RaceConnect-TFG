package org.race_connect.race_connect.dto.CircuitosDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.Circuito;
import org.race_connect.race_connect.modelo.enums.Dificultad;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class CircuitoResponse {
    Long id;
    Long clubId;
    String nombre;
    String descripcion;
    BigDecimal longitudMetros;
    Integer numCarriles;
    Dificultad dificultad;
    Boolean activo;


    public CircuitoResponse toResponse(Circuito c) {
        return new CircuitoResponse(
                c.getId(),
                c.getClub().getId(),
                c.getNombre(),
                c.getDescripcion(),
                c.getLongitudMetros(),
                c.getNumCarriles(),
                c.getDificultad(),
                c.getActivo()
        );
    }
}
