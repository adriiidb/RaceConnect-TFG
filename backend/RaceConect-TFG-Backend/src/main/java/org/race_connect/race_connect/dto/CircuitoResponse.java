package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.Dificultad;

import java.math.BigDecimal;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CircuitoResponse {
    Long id;
    Long clubId;
    String nombre;
    BigDecimal longitudMetros;
    Integer numCarriles;
    Dificultad dificultad;
    Boolean activo;
}
