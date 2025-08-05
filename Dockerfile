FROM ubuntu:22.04

# Обновления и утилиты
RUN apt-get update && apt-get install -y \
    nano curl unzip openjdk-21-jdk tomcat9

# Установка переменных окружения
ENV CATALINA_HOME=/usr/share/tomcat9
ENV CATALINA_BASE=/var/lib/tomcat9

# Настройка JAVA_HOME
RUN ln -s /usr/lib/jvm/java-1.21.0-openjdk-amd64 /usr/lib/jvm/default-java

# Удаляем дефолтный ROOT
RUN rm -rf /var/lib/tomcat9/webapps/ROOT

# Копируем распакованный ReportServer в ROOT
COPY rs/ /var/lib/tomcat9/webapps/ROOT

# Создаём внешнюю папку для конфигурации ReportServer
RUN mkdir -p /opt/reportserver/lib /opt/reportserver/config

# Копируем конфигурационные файлы ReportServer
RUN cp /var/lib/tomcat9/webapps/ROOT/WEB-INF/classes/persistence.properties.example /opt/reportserver/persistence.properties && \
    cp /var/lib/tomcat9/webapps/ROOT/WEB-INF/classes/reportserver.properties /opt/reportserver/reportserver.properties && \
    cp /var/lib/tomcat9/webapps/ROOT/WEB-INF/classes/logging-rs.properties /opt/reportserver/logging-rs.properties

# Настраиваем persistence.properties
RUN echo '# Credentials' >> /opt/reportserver/persistence.properties && \
    echo 'hibernate.connection.username=reportserver' >> /opt/reportserver/persistence.properties && \
    echo 'hibernate.connection.password=reportserver' >> /opt/reportserver/persistence.properties && \
    echo '' >> /opt/reportserver/persistence.properties && \
    echo '# PostgreSQL' >> /opt/reportserver/persistence.properties && \
    echo 'hibernate.dialect=net.datenwerke.rs.utils.hibernate.PostgreSQLDialect' >> /opt/reportserver/persistence.properties && \
    echo 'hibernate.connection.driver_class=org.postgresql.Driver' >> /opt/reportserver/persistence.properties && \
    echo 'hibernate.connection.url=jdbc:postgresql://pg-rs:5432/reportserver' >> /opt/reportserver/persistence.properties

# Создаем setenv.sh с нужными параметрами запуска
RUN echo '#!/bin/sh' > /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JAVA_OPTS="$JAVA_OPTS -Xmx2g -Djava.awt.headless=true -Dfile.encoding=UTF-8 -Drs.configdir=/opt/reportserver"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/java.net=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/jdk.internal.reflect=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/java.lang.invoke=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/java.util=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/java.lang.ref=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/java.lang.reflect=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    echo 'JDK_JAVA_OPTIONS="$JDK_JAVA_OPTIONS --add-opens=java.base/sun.reflect.generics.repository=ALL-UNNAMED"' >> /usr/share/tomcat9/bin/setenv.sh && \
    chmod +x /usr/share/tomcat9/bin/setenv.sh

# Назначаем владельца
RUN chown -R tomcat:tomcat /opt/reportserver /var/lib/tomcat9/webapps/

EXPOSE 8080

# Запуск Tomcat
CMD ["/usr/share/tomcat9/bin/catalina.sh", "run"]
