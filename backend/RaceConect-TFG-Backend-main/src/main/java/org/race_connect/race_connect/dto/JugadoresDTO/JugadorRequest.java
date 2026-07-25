package org.race_connect.race_connect.dto.JugadoresDTO;

import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class JugadorRequest {
    @NotNull
    Long clubId;
    @NotBlank
    @Size(max = 100) String nombre;
    @Email
    @Size(max = 150) String email;
    String avatarUrl;
}
