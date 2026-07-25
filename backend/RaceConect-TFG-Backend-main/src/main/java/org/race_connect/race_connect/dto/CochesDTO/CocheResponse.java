package org.race_connect.race_connect.dto.CochesDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.Coche;
import org.springframework.stereotype.Component;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class CocheResponse {
    Long id;
    Long clubId;
    String marca;
    String modelo;
    Integer numero;
    String color;
    String caracteristicas;
    String iconoUrl;


    public CocheResponse toResponse(Coche c) {
        return new CocheResponse(
                c.getId(),
                c.getClub().getId(),
                c.getMarca(),
                c.getModelo(),
                c.getNumero(),
                c.getColor(),
                c.getCaracteristicas().toString(),
                c.getIconoUrl()
        );
    }
}
