FROM alpine:3.22 AS prepare
WORKDIR /app
COPY target/*.jar app.jar

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=prepare /app/app.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
