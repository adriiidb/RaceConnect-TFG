package org.race_connect.race_connect.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ClubRequest {
    @NotBlank @Size(max = 100) String nombre;
    String logoUrl;
    String configuracionJson;
    @NotBlank
    String firebaseUid;
}
