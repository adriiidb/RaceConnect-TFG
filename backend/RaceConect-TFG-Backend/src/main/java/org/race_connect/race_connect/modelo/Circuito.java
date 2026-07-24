package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.race_connect.race_connect.modelo.enums.Dificultad;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "circuito")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Circuito {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "club_id", nullable = false)
    private Club club;

    @Column(nullable = false, length = 100)
    private String nombre;

    private String descripcion;

    @Column(name = "longitud_metros", precision = 6, scale = 2)
    private BigDecimal longitudMetros;

    @Column(name = "num_carriles")
    private Integer numCarriles = 2;

    @Enumerated(EnumType.STRING)
    private Dificultad dificultad = Dificultad.MEDIO;

    @Column(name = "imagen_url")
    private String imagenUrl;

    private Boolean activo = true;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist void prePersist() { createdAt = LocalDateTime.now(); }
    @PreUpdate  void preUpdate()  { updatedAt = LocalDateTime.now(); }
}