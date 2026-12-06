FROM ubuntu:latest
LABEL authors="jegan"

# Use an official OpenJDK runtime as a parent image
FROM eclipse-temurin:17-jre

# Set the working directory inside the container
WORKDIR /app

# Copy the jar file from the host to the container
COPY build/libs/myapp-0.0.1-SNAPSHOT.jar app.jar

# Expose the port your application will run on
EXPOSE 8082

# Run the Spring Boot application
ENTRYPOINT ["java", "-jar", "app.jar"]