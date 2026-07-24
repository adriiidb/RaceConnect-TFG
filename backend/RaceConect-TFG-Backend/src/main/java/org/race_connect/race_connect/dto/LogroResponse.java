package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.enums.TipoLogro;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class LogroResponse {
    Long id;
    Long jugadorId;
    TipoLogro tipoLogro;
    String titulo;
    LocalDateTime fechaObtencion;
}
