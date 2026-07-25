package org.race_connect.race_connect.modelo;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "jugador")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Jugador {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "club_id", nullable = false)
    private Club club;

    @Column(nullable = false, length = 100)
    private String nombre;

    @Column(length = 150)
    private String email;

    @Column(name = "avatar_url")
    private String avatarUrl;

    @Column(name = "fecha_registro", nullable = false)
    private LocalDateTime fechaRegistro;

    @Column(nullable = false)
    private Integer victorias = 0;

    @Column(nullable = false)
    private Integer podios = 0;

    @Column(nullable = false)
    private Integer mundiales = 0;

    @Column(nullable = false)
    private Integer carreras = 0;


    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "jugador", cascade = CascadeType.ALL)
    private List<ParticipacionCarrera> participaciones = new ArrayList<>();

    @OneToMany(mappedBy = "jugador", cascade = CascadeType.ALL)
    private List<Logro> logros = new ArrayList<>();

    @PrePersist
    void prePersist() { createdAt = fechaRegistro = LocalDateTime.now(); }

    @PreUpdate
    void preUpdate() { updatedAt = LocalDateTime.now(); }



}