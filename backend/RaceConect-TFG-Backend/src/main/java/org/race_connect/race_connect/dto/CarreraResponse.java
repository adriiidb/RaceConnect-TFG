package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.EstadoCarrera;
import org.race_connect.race_connect.modelo.enums.TipoCarrera;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CarreraResponse {
    Long id;
    Long clubId;
    String nombre;
    LocalDateTime fecha;
    TipoCarrera tipo;
    EstadoCarrera estado;
    Integer numVueltas;
    CircuitoResponse circuito;
}
