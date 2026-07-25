package org.race_connect.race_connect.dto.LogrosDTO;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.TipoLogro;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class LogroRequest {
    @NotNull
    Long jugadorId;
    Long carreraId;
    @NotNull
    TipoLogro tipoLogro;
    @NotBlank
    @Size(max = 100) String titulo;
    String descripcion;
}