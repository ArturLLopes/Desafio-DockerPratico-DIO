# 🛒 Marketplace Microservices Architecture

Projeto demonstrativo de **arquitetura de microsserviços**, utilizando **Docker, Docker Compose, Docker Swarm, NGINX e MySQL**, inspirado em padrões adotados por empresas de grande porte (marketplaces, e-commerces e plataformas corporativas).

O objetivo deste repositório é **didático e explicativo**, servindo como material de estudo e portfólio técnico.

---

## 📌 Visão Geral

A aplicação é composta por múltiplos microsserviços independentes, acessados através de um **API Gateway (NGINX)**, totalmente containerizados e preparados para execução em **cluster Docker Swarm**.

Características principais:

* Arquitetura baseada em microsserviços
* Infraestrutura como Código (IaC)
* Escalabilidade horizontal
* Alta disponibilidade
* Separação de responsabilidades

---

## 🧱 Arquitetura

### Componentes

* **NGINX** – API Gateway e Load Balancer
* **Auth Service** – Autenticação de usuários
* **Product Service** – Catálogo de produtos
* **MySQL** – Banco de dados relacional
* **Docker Network / Overlay Network** – Comunicação interna

A documentação completa da arquitetura está disponível em:

```
docs/architecture.md
```

---

## 📁 Estrutura do Projeto

```bash
marketplace-microservices/
│
├── infra/
│   ├── docker-compose.yml
│   ├── nginx/
│   │   ├── nginx.conf
│   │   └── conf.d/gateway.conf
│   └── swarm/
│       ├── stack.yml
│       └── nginx.conf
│
├── services/
│   ├── auth-service/
│   └── product-service/
│
├── docs/
│   └── architecture.md
│
└── README.md
```

---

## 🐳 Infraestrutura com Docker Compose

Utilizada para **ambiente local e desenvolvimento**.

### Principais recursos

* Rede Docker dedicada
* MySQL com volume persistente
* NGINX como API Gateway
* Microsserviços isolados

### Arquivo `docker-compose.yml`

```yaml
version: "3.9"

services:
  nginx:
    image: nginx:1.25-alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/conf.d:/etc/nginx/conf.d:ro
    depends_on:
      - auth-service
      - product-service
    networks:
      - marketplace-net

  mysql:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_USER: app
      MYSQL_PASSWORD: app
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - marketplace-net

  auth-service:
    build: ../services/auth-service
    networks:
      - marketplace-net

  product-service:
    build: ../services/product-service
    networks:
      - marketplace-net

volumes:
  mysql_data:

networks:
  marketplace-net:
    driver: bridge
```

### Subindo o ambiente local

```bash
cd infra
docker compose up -d --build
```

---

## 🌐 API Gateway – NGINX

Responsável por rotear as requisições para os microsserviços corretos.

### Exemplo `gateway.conf`

```nginx
upstream auth_service {
    server auth-service:8080;
}

upstream product_service {
    server product-service:8080;
}

server {
    listen 80;

    location /auth {
        proxy_pass http://auth_service;
    }

    location /products {
        proxy_pass http://product_service;
    }
}
```

---

## 🧩 Microsserviços

Cada microsserviço é:

* Independente
* Stateless
* Containerizado
* Com banco isolado por contexto

### Auth Service (exemplo)

* Java 17
* Spring Boot
* Health Check
* Dockerfile multi-stage

### Exemplo de Dockerfile

```dockerfile
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
```

---

## 🐝 Docker Swarm (Cluster)

O projeto está preparado para execução em **Docker Swarm**, permitindo:

* Replicação de serviços
* Load balancing automático
* Alta disponibilidade

### Inicializando o Swarm

```bash
docker swarm init
```

### Build das imagens

```bash
docker build -t auth-service:1.0.0 services/auth-service
docker build -t product-service:1.0.0 services/product-service
```

### Deploy da stack

```bash
cd infra/swarm
docker stack deploy -c stack.yml marketplace
```

### Escalando serviços

```bash
docker service scale marketplace_auth-service=5
```

---

## 📈 Boas Práticas Aplicadas

* Infraestrutura como Código (IaC)
* Microsserviços stateless
* API Gateway
* Banco isolado por serviço
* Containers leves
* Deploy declarativo
* Documentação arquitetural

---


## 🚀 Como Executar o Projeto (Docker Swarm)

Esta seção descreve **todos os comandos necessários para subir, operar e gerenciar** a aplicação em um ambiente **Docker Swarm**, simulando um cenário real de produção.

---

### 1️⃣ Pré-requisitos

No nó **Manager** do cluster:

```bash
docker --version
docker compose version
docker info | grep Swarm
```

Caso o Swarm ainda não esteja inicializado:

```bash
docker swarm init
```

---

### 2️⃣ Adicionar nós ao cluster (opcional)

No manager:

```bash
docker swarm join-token worker
```

Nos nós workers, execute o comando retornado, por exemplo:

```bash
docker swarm join --token SWMTKN-1-xxxxx 192.168.0.10:2377
```

Verificar nós do cluster:

```bash
docker node ls
```

---

### 3️⃣ Build das imagens Docker

Na raiz do projeto:

```bash
docker build -t micro-auth ./services/auth-service
docker build -t micro-product ./services/product-service
docker build -t micro-order ./services/order-service
```

Opcionalmente, enviar para um registry (Docker Hub ou privado):

```bash
docker tag micro-auth seuusuario/micro-auth:latest
docker tag micro-product seuusuario/micro-product:latest
docker tag micro-order seuusuario/micro-order:latest

docker push seuusuario/micro-auth:latest
docker push seuusuario/micro-product:latest
docker push seuusuario/micro-order:latest
```

---

### 4️⃣ Deploy da stack no Docker Swarm

```bash
docker stack deploy -c docker-compose.yml ecommerce
```

> `ecommerce` é o nome da stack usada no cluster.

---

### 5️⃣ Verificar serviços e containers

```bash
docker stack services ecommerce
docker service ls
docker ps
```

---

### 6️⃣ Ver logs dos serviços

```bash
docker service logs ecommerce_auth-service
docker service logs ecommerce_product-service
docker service logs ecommerce_order-service
docker service logs ecommerce_nginx
```

Logs em tempo real:

```bash
docker service logs --follow ecommerce_nginx
```

---

### 7️⃣ Escalar microsserviços

Exemplo: escalar o serviço de pedidos para 5 réplicas:

```bash
docker service scale ecommerce_order-service=5
```

Verificar status:

```bash
docker service ps ecommerce_order-service
```

---

### 8️⃣ Testar a aplicação

Via navegador ou `curl`:

```bash
curl http://localhost/auth
curl http://localhost/products
curl http://localhost/orders
```

Ou usando o IP do manager:

```bash
curl http://IP_DO_MANAGER/auth
```

---

### 9️⃣ Atualizar serviços sem downtime

```bash
docker service update \
  --image seuusuario/micro-auth:latest \
  ecommerce_auth-service
```

O Docker Swarm realiza **rolling update automático**, garantindo alta disponibilidade.

---

### 🔟 Remover a stack

```bash
docker stack rm ecommerce
```

Verificar remoção:

```bash
docker service ls
```

---

### 1️⃣1️⃣ Encerrar o Swarm (opcional)

```bash
docker swarm leave --force
```

---

## 🚀 Evoluções Futuras

* Novos microsserviços (Pedidos, Pagamentos)
* Autenticação JWT
* Observabilidade (logs e métricas)
* Replicação MySQL
* Migração para Kubernetes

---

## 📚 Conclusão

Este projeto demonstra uma **base sólida de arquitetura moderna**, aplicável a ambientes reais, servindo como **material de estudo, referência técnica e portfólio profissional**.

---

👨‍💻 Desenvolvido para fins educacionais e demonstrativos.


## 📌 Observações Importantes

* Projeto preparado para **escala horizontal**
* Infraestrutura compatível com **ambientes corporativos**
* Arquitetura facilmente adaptável para **Kubernetes**
* Ideal para **desafios técnicos, estudos e portfólio profissional**

---

🚀 **Este projeto demonstra domínio prático de Docker, Swarm, microsserviços e boas práticas de mercado.**
