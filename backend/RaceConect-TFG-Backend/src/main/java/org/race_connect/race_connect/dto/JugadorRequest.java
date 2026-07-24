package org.race_connect.race_connect.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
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
