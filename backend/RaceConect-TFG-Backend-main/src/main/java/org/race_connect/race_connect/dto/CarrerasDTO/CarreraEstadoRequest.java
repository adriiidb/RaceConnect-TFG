package org.race_connect.race_connect.dto.CarrerasDTO;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.EstadoCarrera;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CarreraEstadoRequest {
    @NotNull
    EstadoCarrera estadoCarrera;
}
