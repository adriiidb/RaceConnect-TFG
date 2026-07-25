# Imagen base con Java 17
FROM eclipse-temurin:17-jdk-alpine

# Directorio de trabajo
WORKDIR /app

# Copiamos todos los archivos
COPY . .

# Aseguramos permisos de ejecución para Maven Wrapper
RUN chmod +x mvnw

# Construimos la app y saltamos tests
RUN ./mvnw clean package -DskipTests

# Exponemos el puerto 8080
EXPOSE 8080

# Ejecutamos cualquier .jar generado en target/
CMD java -jar target/*.jar
