FROM alpine:3.22 AS prepare
WORKDIR /app
COPY target/*.jar app.jar

FROM eclipse-temurin:21-jre-jammy
RUN useradd --system --user-group --no-create-home appuser
WORKDIR /app
COPY --from=prepare --chown=appuser:appuser /app/app.jar app.jar
USER appuser
EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.jar"]
