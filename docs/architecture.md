# 🏗️ Architecture Overview

## 1. Visão Geral

Este projeto implementa uma **arquitetura de microsserviços** com foco em **escalabilidade, alta disponibilidade e boas práticas de mercado**, inspirado em sistemas de grande porte como marketplaces, e-commerces e plataformas corporativas.

A solução é baseada em **containers Docker**, utilizando **NGINX como API Gateway**, **microsserviços independentes** e **MySQL** como banco de dados, com preparação para execução em **cluster Docker Swarm**.

---

## 2. Objetivos da Arquitetura

A arquitetura foi desenhada para atender aos seguintes objetivos:

* Escalabilidade horizontal de serviços
* Isolamento e independência entre microsserviços
* Facilidade de deploy e replicação
* Infraestrutura como Código (IaC)
* Padronização para ambientes local e cluster
* Facilidade de manutenção e evolução

---

## 3. Estilo Arquitetural

O sistema adota o padrão de **Microsserviços**, onde cada serviço:

* Possui responsabilidade única
* Pode ser desenvolvido, testado e implantado de forma independente
* Comunica-se via HTTP/REST
* Não mantém estado (stateless)

Além disso, aplica conceitos de:

* API Gateway
* Bounded Context (DDD)
* Containerização
* Orquestração de containers

---

## 4. Componentes da Arquitetura

### 4.1 Cliente

Responsável por consumir a API exposta pelo sistema. Pode ser um frontend web, aplicativo mobile ou qualquer outro consumidor HTTP.

---

### 4.2 NGINX – API Gateway

O NGINX atua como **ponto único de entrada** do sistema, sendo responsável por:

* Receber todas as requisições externas
* Redirecionar chamadas para o microsserviço correto
* Atuar como Load Balancer
* Abstrair a topologia interna dos serviços

---

### 4.3 Auth Service

Microsserviço responsável por:

* Autenticação de usuários
* Validação de credenciais
* Emissão e validação de tokens (futuro)

É um serviço **stateless** e possui seu próprio banco de dados.

---

### 4.4 Product Service

Microsserviço responsável por:

* Gerenciamento de produtos
* Consulta de catálogo
* Manutenção de dados relacionados a produtos

Assim como os demais, é isolado e independente.

---

### 4.5 Banco de Dados (MySQL)

O sistema utiliza **MySQL**, com separação lógica por contexto:

* `auth_db` → exclusivo do Auth Service
* `product_db` → exclusivo do Product Service

Essa separação reduz acoplamento e facilita escalabilidade e manutenção.

---

## 5. Comunicação entre Serviços

* A comunicação é feita via **HTTP/REST**
* O cliente nunca acessa serviços diretamente
* Todo tráfego externo passa pelo **NGINX**
* Os serviços comunicam-se apenas dentro da rede Docker

Esse modelo aumenta a segurança e o controle do sistema.

---

## 6. Arquitetura de Containers

Cada componente roda em seu próprio container:

* NGINX Container
* Auth Service Container
* Product Service Container
* MySQL Container

Todos os containers estão conectados a uma **rede Docker dedicada**, permitindo resolução de nomes via DNS interno.

---

## 7. Estratégia de Escalabilidade

A escalabilidade é obtida através de:

* Serviços stateless
* Replicação horizontal de containers
* Load balancing via NGINX
* Orquestração com Docker Swarm

Exemplo:

* Múltiplas instâncias do Auth Service
* Distribuição automática de requisições

---

## 8. Estratégia de Alta Disponibilidade

* Containers podem ser reiniciados automaticamente
* Serviços replicados em múltiplos nós do cluster
* Falha de um container não impacta o sistema como um todo

---

## 9. Deploy e Ambientes

### Ambiente Local

* Docker Compose
* Execução simples para desenvolvimento

### Ambiente de Cluster

* Docker Swarm
* Serviços distribuídos em nós manager e workers
* Deploy declarativo via stack

---

## 10. Infraestrutura como Código (IaC)

Toda a infraestrutura é definida via arquivos versionados:

* `docker-compose.yml`
* `Dockerfile` de cada serviço
* Configurações do NGINX

Isso garante:

* Reprodutibilidade
* Padronização
* Facilidade de manutenção

---

## 11. Decisões Arquiteturais

### Por que Docker?

* Portabilidade
* Isolamento
* Padronização de ambientes

### Por que NGINX?

* Alta performance
* Confiabilidade
* Ampla adoção no mercado

### Por que Docker Swarm?

* Curva de aprendizado menor
* Integração nativa com Docker
* Ideal para projetos de pequeno e médio porte

### Por que MySQL?

* Banco relacional maduro
* Alta confiabilidade
* Amplamente utilizado no mercado

---

## 12. Evoluções Futuras

Possíveis evoluções do projeto:

* Inclusão de novos microsserviços (Pedidos, Pagamentos)
* Autenticação baseada em JWT
* Observabilidade (logs, métricas)
* Replicação de banco de dados
* Migração para Kubernetes

---

## 13. Conclusão

Esta arquitetura foi projetada para ser **simples, robusta e escalável**, seguindo padrões utilizados em ambientes corporativos reais. Ela serve como base sólida para evolução contínua e aprendizado em sistemas distribuídos.
