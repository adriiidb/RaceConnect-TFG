package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "participante_campeonato")
@Getter
@Setter
@NoArgsConstructor
public class ParticipanteCampeonato {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "campeonato_id", nullable = false)
    private Long campeonatoId;

    @Column(name = "jugador_id", nullable = false)
    private Long jugadorId;

    @Column(name = "posicion_campeonato")
    private Integer posicionCampeonato;


    @Column(name = "puntos")
    private Integer puntos;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    @PreUpdate
    void preUpdate() { updatedAt = LocalDateTime.now(); }
}
