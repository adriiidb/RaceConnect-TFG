package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class JugadorResponse {
    Long id;
    Long clubId;
    String nombre;
    String email;
    String avatarUrl;
    LocalDateTime fechaRegistro;
}