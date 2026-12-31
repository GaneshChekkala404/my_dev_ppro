FROM gcr.io/distroless/java21-debian13:nonroot

WORKDIR /app
COPY --chown=nonroot:nonroot target/*.jar app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
