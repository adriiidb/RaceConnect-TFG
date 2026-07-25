package org.race_connect.race_connect.dto.CircuitosDTO;

import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.Dificultad;

import java.math.BigDecimal;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CircuitoRequest {
    @NotNull
    Long clubId;
    @NotBlank
    @Size(max = 100) String nombre;
    String descripcion;
    BigDecimal longitudMetros;
    @Min(1) @Max(8) Integer numCarriles;
    Dificultad dificultad;
    Boolean activo;
}
