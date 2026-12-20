FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app
COPY pom.xml ./
COPY src ./src
RUN mvn -B -DskipTests package

FROM tomcat:10.1-jre17-temurin

COPY --from=build /app/target/GameNest.war /usr/local/tomcat/webapps/GameNest.war
EXPOSE 8080
