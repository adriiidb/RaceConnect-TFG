package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.time.LocalTime;

@Entity
@Table(name = "participacion_carrera")
@Getter
@Setter
@NoArgsConstructor
public class ParticipacionCarrera {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "carrera_id", nullable = false)
    private Carrera carrera;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "jugador_id", nullable = false)
    private Jugador jugador;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "coche_id", nullable = false)
    private Coche coche;

    private Integer posicion;

    @Column(name = "tiempo_total")
    private LocalTime tiempoTotal;

    @Column(name = "mejor_vuelta")
    private LocalTime mejorVuelta;

    @Column(name = "vueltas_completadas")
    private Integer vueltasCompletadas = 0;

    private Boolean descalificado = false;

    private String notas;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @PrePersist void prePersist() { createdAt = LocalDateTime.now(); }
}