package org.race_connect.race_connect.dto.CampeonatosDTO;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.race_connect.race_connect.dto.CarrerasDTO.CarreraResponse;
import org.race_connect.race_connect.dto.JugadoresDTO.JugadorResponse;
import org.race_connect.race_connect.modelo.Campeonato;
import org.race_connect.race_connect.modelo.enums.EstadoCampeonato;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Component
public class CampeonatoResponse {
    Long id;
    Long clubId;
    String nombre;
    LocalDate fechaInicio;
    LocalDate fechaFin;
    Integer totalCarreras;
    Integer totalParticipantes;
    List<CarreraResponse> listaCarreras;
    List<JugadorResponse> listaJugadores;
    EstadoCampeonato estado;


    public CampeonatoResponse toResponse(Campeonato c){

        CarreraResponse carreraResponse = new CarreraResponse();

        JugadorResponse jugadorResponse = new JugadorResponse();

        List<CarreraResponse> carrerasResponse = c.getCarreras() != null
                ? c.getCarreras().stream()
                .map(carreraResponse::toResponse)
                .collect(Collectors.toList())
                : Collections.emptyList();

        List<JugadorResponse> jugadoresResponse = c.getJugadores() != null
                ? c.getJugadores().stream()
                .map(jugadorResponse::toResponse)
                .collect(Collectors.toList())
                : Collections.emptyList();

        return new CampeonatoResponse(
                c.getId(),
                c.getClub().getId(),
                c.getNombre(),
                c.getFechaInicio(),
                c.getFechaFin(),
                c.getTotalCarreras(),
                c.getTotalParticipantes(),
                carrerasResponse,
                jugadoresResponse,
                c.getEstado()
        );
    }
}
