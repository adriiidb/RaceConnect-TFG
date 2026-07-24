package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.EstadoCampeonato;

import java.time.LocalDate;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CampeonatoResponse {
    Long id;
    Long clubId;
    String nombre;
    LocalDate fechaInicio;
    LocalDate fechaFin;
    EstadoCampeonato estado;
}
