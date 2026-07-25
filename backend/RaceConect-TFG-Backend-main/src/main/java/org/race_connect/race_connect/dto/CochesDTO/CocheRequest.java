package org.race_connect.race_connect.dto.CochesDTO;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Map;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class CocheRequest {
    @NotNull
    Long clubId;
    @NotBlank
    @Size(max = 50) String marca;
    @NotBlank @Size(max = 50) String modelo;
    Integer numero;
    @Size(max = 30) String color;
    Map<String,Object> caracteristicas;
    String iconoUrl;
}