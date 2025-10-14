### API de Quadros e Círculos

API RESTful para gerenciamento de quadros e círculos com validações geométricas, desenvolvida em Ruby on Rails. Permite cadastrar quadros e círculos, aplicando regras de posicionamento espacial para evitar sobreposições e garantir que os círculos estejam contidos dentro dos quadros.

### Pré-requisitos
Docker
Docker Compose

# Clone o repositório
```bash
git clone https://github.com/ewertoncodes/technical_challenge.git
cd technical_challenge

# Execute a aplicação
docker-compose up --build

docker compose run web bundle exec rails db:migrate
```
A API estará disponível em: http://localhost:3000
A documentação Swagger estará disponível em: http://localhost:3000/api-docs

### Testes
```bash
docker-compose run web rspec
```

Este comando executa todos os testes automatizados da aplicação.
