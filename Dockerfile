FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /workspace
COPY pom.xml .
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre

WORKDIR /app
COPY --from=build /workspace/target/smart-asset-management-1.0.0.jar /app/app.jar

# Vercel's default container port is 80. H2 and uploads are temporary demo storage.
ENV PORT=80 \
    SPRING_DATASOURCE_URL="jdbc:h2:mem:smart_asset_db;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1" \
    SPRING_DATASOURCE_DRIVER_CLASS_NAME=org.h2.Driver \
    SPRING_DATASOURCE_USERNAME=sa \
    SPRING_DATASOURCE_PASSWORD= \
    APP_UPLOAD_DIR=/tmp/uploads

EXPOSE 80
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
