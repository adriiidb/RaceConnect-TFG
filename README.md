# 🏎️ Race Connect

Race Connect es una aplicación móvil y para tablet para la gestión integral de clubes y competiciones de **Scalextric / slot**. Permite organizar carreras, administrar pilotos, coches y circuitos, registrar tiempos por vuelta en tiempo real y llevar el seguimiento de campeonatos y logros, todo desde una única plataforma.

Proyecto **TFG (2º DAM)** — IES Segundo de Chomón — 2026
Desarrollado por [Adrián Domingo](https://github.com/adriiidb) y Rubén Garcés

> 📄 Memoria completa del proyecto disponible [aquí](./docs/memoria.pdf) *(añade el PDF a esta ruta o enlázalo donde corresponda)*

---

## 📱 Capturas de la aplicación

| Login | Menú principal |
|---|---|
| ![Login](./docs/screenshots/login.png) | ![Menú principal](./docs/screenshots/menu-principal.png) |

| Preconfiguración de carrera | Carrera en curso |
|---|---|
| ![Preconfiguración de carrera](./docs/screenshots/preconfiguracion-carrera.png) | ![Carrera en curso](./docs/screenshots/carrera-en-curso.png) |

---

## ✨ Funcionalidades principales

- 🔐 Autenticación con email/contraseña y Google Sign-In (Firebase Auth)
- 🏁 Gestión de clubes, pilotos, coches y circuitos (CRUD completo)
- ⏱️ Motor de carrera en tiempo real: cuenta atrás, cronómetro, registro de vueltas y posiciones en vivo
- 🏆 Sistema de logros automáticos (10 tipos: primera victoria, hat-trick, campeón, racha de victorias...)
- 📅 Gestión de campeonatos con reglas de puntuación configurables
- 📊 Clasificaciones y estadísticas históricas por piloto

---

## 🛠️ Stack tecnológico

**Frontend**
- [Flutter](https://flutter.dev) / Dart — app multiplataforma (Android/iOS/tablet)
- Provider — gestión de estado
- Firebase Auth + flutter_secure_storage

**Backend**
- [Spring Boot 4](https://spring.io/projects/spring-boot) (Java) — API REST
- Spring Data JPA + PostgreSQL
- Firebase Admin SDK
- Docker — despliegue containerizado en Render

**Diseño**
- Figma — mockups, wireframes y prototipo navegable

---

## 📂 Estructura del repositorio

```
RaceConnect-TFG/
├── race_connect/              # Frontend Flutter
│   └── lib/
│       ├── models/
│       ├── providers/
│       ├── services/
│       ├── screens/
│       └── widgets/
└── backend/
    ├── RaceConect-TFG-Backend/  # Backend Spring Boot
    │   └── src/main/java/org/race_connect/race_connect/
    │       ├── config/
    │       ├── controller/
    │       ├── dto/
    │       ├── modelo/
    │       ├── repositorio/
    │       └── service/
    └── script_bd/               # Script SQL de la base de datos
```

---

## 🚀 Cómo levantar el proyecto en local
### IMPORTANTE: QUIZAS EL PROYECTO NO LEVANTA ACTUALMENTE DEBIDO A QUE AL ESTAR HOSTEADO EN UN HOST PÚBLICO COMO LO ES RENDER O SUPABASE, EL PROYECTO SE PAUSA, EN CASO DE ENCONTRARSE CON ESO Y ESTAR INTERESADOS EN PROFUNDIZAR EN VER LA APLICACIÓN Y DEMÁS CONTACTARME: adridomingo7200@gmail.com
### Backend (Spring Boot)

Requisitos: JDK 17+, Maven, PostgreSQL

```bash
cd backend/RaceConect-TFG-Backend

# Configurar backend/RaceConect-TFG-Backend/src/main/resources/application.properties
# con la conexión a tu PostgreSQL

# Añadir el fichero de credenciales de Firebase Admin SDK
# (serviceAccountKey.json) en src/main/resources/

./mvnw spring-boot:run
```

El servidor arrancará en `http://localhost:8080`.

### Frontend (Flutter)

Requisitos: Flutter SDK 3.10+, Android Studio o VS Code con plugin de Flutter

```bash
cd race_connect

flutter pub get

# Configurar Firebase para el proyecto
flutterfire configure

flutter run
```

---

## 🗄️ Modelo de datos

La base de datos (PostgreSQL) gira en torno a la entidad **Club**, del que dependen jugadores, coches, circuitos, carreras y campeonatos. Cada carrera registra sus participaciones (vueltas, tiempos, posición) y los campeonatos agrupan varias carreras mediante una tabla intermedia.

El script de creación de la base de datos está disponible en [`backend/script_bd/script.sql`](./backend/script_bd/script.sql).

---

## 📖 Documentación de la API

La API REST expone más de 40 endpoints organizados por recurso (jugadores, clubes, circuitos, carreras, coches, campeonatos, logros...).

Documentación interactiva desplegada: https://adriiidb.github.io/raceconnect-api-docs/

---

## 🔭 Líneas futuras

- Validación de tokens Firebase JWT en todos los endpoints
- Notificaciones push (Firebase Cloud Messaging)
- Modo offline con sincronización diferida
- Dashboard de estadísticas avanzado y ranking tipo ELO
- Soporte multi-club con roles diferenciados

---

## 📄 Licencia

Proyecto académico desarrollado como Trabajo Fin de Grado (2º DAM).
