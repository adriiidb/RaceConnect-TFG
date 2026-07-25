package org.race_connect.race_connect.dto.ClubesDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.modelo.Club;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class ClubResponse {
    Long id;
    String nombre;
    String descripcion;
    LocalDateTime fechaCreacion;
    String logoUrl;
    String firebaseUid;


    public ClubResponse toResponse(Club c) {
        return new ClubResponse(
                c.getId(),
                c.getNombre(),
                c.getDescripcion(),
                c.getFechaCreacion(),
                c.getLogoUrl(),
                c.getFirebaseUid()
        );
    }
}
