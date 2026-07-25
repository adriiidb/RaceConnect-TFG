package org.race_connect.race_connect.dto.CarrerasDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.dto.CircuitosDTO.CircuitoResponse;
import org.race_connect.race_connect.modelo.Carrera;
import org.race_connect.race_connect.modelo.enums.EstadoCarrera;
import org.race_connect.race_connect.modelo.enums.TipoCarrera;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class CarreraResponse {
    Long id;
    Long clubId;
    String nombre;
    LocalDateTime fecha;
    TipoCarrera tipo;
    EstadoCarrera estado;
    Integer numVueltas;
    CircuitoResponse circuito;

    public CarreraResponse toResponse(Carrera c){

        CircuitoResponse circuitoResponse=new CircuitoResponse();

        return new CarreraResponse(
                c.getId(),
                c.getClub().getId(),
                c.getNombre(),
                c.getFecha(),
                c.getTipo(),
                c.getEstado(),
                c.getNumVueltas(),
                circuitoResponse.toResponse(c.getCircuito())
        );
    }
}
