FROM gcr.io/distroless/java21-debian13:nonroot

WORKDIR /app
COPY --chown=65532:65532 target/*.jar app.jar

EXPOSE 8081
ENTRYPOINT ["java", "-jar", "app.jar"]
