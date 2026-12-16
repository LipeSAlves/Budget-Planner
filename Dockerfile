# =============================================================================
# Etapa 1: build (compila o projeto e gera o .jar executável)
# =============================================================================
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copia primeiro só o pom.xml e baixa as dependências.
# Assim, o cache do Docker é reaproveitado enquanto o pom.xml não mudar.
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

# Agora copia o código-fonte e empacota a aplicação (sem rodar testes).
COPY src ./src
RUN mvn -B -q clean package -DskipTests

# =============================================================================
# Etapa 2: runtime (imagem final, enxuta, só com o JRE e o .jar)
# =============================================================================
FROM eclipse-temurin:21-jre-alpine AS runtime

WORKDIR /app

# Cria um usuário sem privilégios para rodar a aplicação.
RUN addgroup -S app && adduser -S app -G app

# Copia apenas o .jar gerado na etapa de build.
COPY --from=build /app/target/*.jar app.jar

USER app

EXPOSE 8080

# A aplicação lê as configurações por variáveis de ambiente
# (DB_HOST, DB_PORT, DB_NAME, DB_USERNAME, DB_PASSWORD, OPENAI_API_KEY).
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
