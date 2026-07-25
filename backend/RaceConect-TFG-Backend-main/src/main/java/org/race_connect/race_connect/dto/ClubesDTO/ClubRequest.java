package org.race_connect.race_connect.dto.ClubesDTO;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Map;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ClubRequest {
    @NotBlank @Size(max = 100) String nombre;
    @Size(max = 50) String descripcion;
    String logoUrl;
    Map<String, Object> configuracionJson;
    @NotBlank
    String firebaseUid;
}
