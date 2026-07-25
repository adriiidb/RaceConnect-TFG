package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Data
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "carrera_campeonato")
@Getter
@Setter
@ToString
public class CarreraCampeonato {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "campeonato_id", nullable = false)
    private Long campeonatoId;

    @Column(name = "carrera_id", nullable = false)
    private Long carreraId;

    @Column(name = "orden")
    private Integer orden;

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }
}
