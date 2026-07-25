package org.race_connect.race_connect.dto.CampeonatosDTO;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.dto.CarrerasCampeonatoDTO.CarreraCampeonatoRequest;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CampeonatoRequest {
    @NotNull
    Long clubId;
    @NotBlank
    @Size(max = 100) String nombre;
    String descripcion;
    @NotNull
    LocalDate fechaInicio;
    LocalDate fechaFin;
    @NotBlank
    @Size(max = 20)
    String estado;
    Map<String,Object> reglasPuntuacion;

    List<CarreraCampeonatoRequest> carreras;
}
