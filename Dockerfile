# ---------- Frontend build ----------
FROM node:20 AS web-build
WORKDIR /web
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ .
RUN npm run build

# ---------- Backend build ----------
FROM maven:3.9-eclipse-temurin-21 AS backend-build
WORKDIR /build
COPY pom.xml .
RUN mvn -q -DskipTests dependency:go-offline
COPY src ./src
# If your backend reads env like hf.token, keep it external (don’t bake secrets)
RUN mvn -q -DskipTests package

# ---------- Runtime ----------
FROM eclipse-temurin:21-jre
WORKDIR /app
# Copy the jar (adjust if your jar name is fixed)
COPY --from=backend-build /build/target/*.jar /app/app.jar
# Serve built frontend as static files from /app/public via your backend (or reverse proxy)
COPY --from=web-build /web/dist /app/public
EXPOSE 8080
ENV JAVA_OPTS=""
CMD ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
