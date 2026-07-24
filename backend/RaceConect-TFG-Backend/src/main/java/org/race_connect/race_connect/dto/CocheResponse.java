package org.race_connect.race_connect.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CocheResponse {
    Long id;
    Long clubId;
    String marca;
    String modelo;
    Integer numero;
    String color;
}
