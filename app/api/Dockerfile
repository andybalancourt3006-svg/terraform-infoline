# ============================================================
# Image de l'API InfoLine — build multi-stage
# Les tests sont exécutés par le pipeline CI AVANT la construction de l'image
# (ils ont besoin de Docker pour lancer PostgreSQL via Testcontainers).
# ============================================================

# ---- Étape 1 : compilation (JDK + Maven, ~ image lourde, jetée à la fin) ----
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /build
# On copie d'abord le pom.xml seul : tant qu'il ne change pas,
# Docker réutilise le cache des dépendances téléchargées (build plus rapide).
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

# ---- Étape 2 : exécution (JRE seul, plus légère et moins de surface d'attaque) ----
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
# Version gravée dans l'image (tag Git fourni par le pipeline) : la même image garde
# la même version en test, en staging et en prod
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
# Utilisateur non-root : si l'application est compromise, l'attaquant n'est pas root
RUN addgroup -S infoline && adduser -S infoline -G infoline
COPY --from=build /build/target/infoline-api.jar app.jar
USER infoline
EXPOSE 8080
# -XX:MaxRAMPercentage : Java adapte sa mémoire à la limite RAM du conteneur
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
