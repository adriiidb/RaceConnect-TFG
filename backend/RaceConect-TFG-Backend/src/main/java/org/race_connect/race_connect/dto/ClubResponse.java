package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ClubResponse {
    Long id;
    String nombre;
    LocalDateTime fechaCreacion;
    String logoUrl;
    String firebaseUid;
}
