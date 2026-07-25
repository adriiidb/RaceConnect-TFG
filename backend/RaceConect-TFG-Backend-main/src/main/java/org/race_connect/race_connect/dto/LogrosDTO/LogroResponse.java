package org.race_connect.race_connect.dto.LogrosDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.Logro;
import org.race_connect.race_connect.modelo.enums.TipoLogro;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class LogroResponse {
    Long id;
    Long jugadorId;
    TipoLogro tipoLogro;
    String titulo;
    String descripcion;
    LocalDateTime fechaObtencion;


    public LogroResponse toResponse(Logro l){
        return new LogroResponse(
                l.getId(),
                l.getJugador().getId(),
                l.getTipoLogro(),
                l.getTitulo(),
                l.getDescripcion(),
                l.getFechaObtencion()
        );
    }
}
