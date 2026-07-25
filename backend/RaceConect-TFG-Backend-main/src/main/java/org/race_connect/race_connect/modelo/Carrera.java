package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.race_connect.race_connect.modelo.enums.EstadoCarrera;
import org.race_connect.race_connect.modelo.enums.TipoCarrera;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

// Carrera.java
@Entity
@Table(name = "carrera")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Carrera {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "club_id", nullable = false)
    private Club club;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "circuito_id", nullable = false)
    private Circuito circuito;

    @Column(nullable = false, length = 100)
    private String nombre;

    @Column(nullable = false)
    private LocalDateTime fecha;

    @Enumerated(EnumType.STRING)
    private TipoCarrera tipo = TipoCarrera.INDIVIDUAL;

    @Enumerated(EnumType.STRING)
    private EstadoCarrera estado = EstadoCarrera.PENDIENTE;

    @Column(name = "num_vueltas")
    private Integer numVueltas = 20;

    private String observaciones;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "carrera", cascade = CascadeType.ALL)
    private List<ParticipacionCarrera> participaciones = new ArrayList<>();

    @PrePersist void prePersist() { createdAt = LocalDateTime.now(); }
    @PreUpdate  void preUpdate()  { updatedAt = LocalDateTime.now(); }
}
