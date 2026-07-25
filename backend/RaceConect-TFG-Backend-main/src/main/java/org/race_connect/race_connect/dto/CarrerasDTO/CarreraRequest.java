package org.race_connect.race_connect.dto.CarrerasDTO;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.TipoCarrera;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CarreraRequest {
    @NotNull Long clubId;
    @NotNull
    Long circuitoId;
    @NotBlank
    @Size(max = 100) String nombre;
    @NotNull
    LocalDateTime fecha;
    TipoCarrera tipo;
    @Min(1) Integer numVueltas;
    String observaciones;
}
