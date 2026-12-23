✅ Projeto 'task_management' criado com sucesso!
🌐 Acesse:            http://task_management.localhost
🗄️  Banco de dados:    task_management  (usuário: root / senha: root)
📧 E-mails (MailHog): http://localhost:8025


# Desafio Laravel — Gerenciamento de Tarefas

## Descrição

Desenvolver uma API REST utilizando Laravel para gerenciamento
de tarefas, permitindo cadastrar, consultar, atualizar e
excluir registros.

O objetivo deste desafio é praticar os fundamentos do Laravel
e aplicar boas práticas de desenvolvimento backend.

## Tecnologias

- PHP
- Laravel
- MySQL ou PostgreSQL
- Composer
- Postman ou Insomnia
- Git

## Requisitos funcionais

- [ ] Cadastrar uma tarefa.
- [ ] Listar todas as tarefas.
- [ ] Consultar uma tarefa pelo ID.
- [ ] Atualizar uma tarefa.
- [ ] Excluir uma tarefa.
- [ ] Filtrar tarefas por status.

## Estrutura do banco de dados

### Tabela: tasks

| Campo | Tipo | Obrigatório |
|---|---|---|
| id | BIGINT | Sim |
| title | VARCHAR(150) | Sim |
| description | TEXT | Não |
| status | VARCHAR(20) | Sim |
| due_date | DATE | Não |
| created_at | TIMESTAMP | Automático |
| updated_at | TIMESTAMP | Automático |

### Status permitidos

- pending — Pendente.
- in_progress — Em andamento.
- completed — Concluída.

## Regras de negócio

1. O título da tarefa é obrigatório e deve possuir
   no máximo 150 caracteres.
2. A descrição é opcional.
3. O status inicial deve ser pending, caso não seja informado.
4. O status deve possuir um dos valores permitidos.
5. A data de vencimento deve ser uma data válida,
   caso seja informada.
6. Ao consultar, atualizar ou excluir uma tarefa inexistente,
   a API deve retornar HTTP 404.
7. Dados inválidos devem retornar HTTP 422.

## Endpoints

| Método | Endpoint | Descrição |
|---|---|---|
| GET | /api/tasks | Listar tarefas |
| GET | /api/tasks/{id} | Consultar tarefa |
| POST | /api/tasks | Cadastrar tarefa |
| PUT | /api/tasks/{id} | Atualizar tarefa |
| DELETE | /api/tasks/{id} | Excluir tarefa |

### Exemplo de filtro por status

GET /api/tasks?status=pending

## Exemplo de payload

### Cadastro de tarefa

POST /api/tasks

```json
{
    "title": "Estudar Laravel",
    "description": "Implementar um CRUD de tarefas",
    "status": "pending",
    "due_date": "2027-01-15"
}
```

### Atualização de tarefa

PUT /api/tasks/1

```json
{
    "title": "Estudar Laravel",
    "description": "Finalizar o CRUD de tarefas",
    "status": "completed",
    "due_date": "2027-01-15"
}
```

## Requisitos técnicos

- Utilizar migrations para criação da tabela.
- Utilizar Eloquent ORM.
- Criar uma Model para representar a tarefa.
- Criar um Controller responsável pelo CRUD.
- Utilizar Form Requests para validação.
- Retornar respostas no formato JSON.
- Utilizar os códigos HTTP adequados.
- Registrar as alterações utilizando Git.

## Códigos HTTP esperados

| Código | Descrição |
|---|---|
| 200 | Operação realizada com sucesso |
| 201 | Registro criado com sucesso |
| 204 | Registro excluído com sucesso |
| 404 | Registro não encontrado |
| 422 | Erro de validação |

## Diferenciais (opcionais)

- [ ] Implementar paginação na listagem.
- [ ] Implementar busca pelo título.
- [ ] Implementar ordenação por data de vencimento.
- [ ] Utilizar API Resources.
- [ ] Criar Factories e Seeders.
- [ ] Desenvolver testes automatizados com Pest ou PHPUnit.
- [ ] Configurar o ambiente utilizando Docker.

## Critérios de avaliação

- Organização do código.
- Funcionamento dos endpoints.
- Validação dos dados.
- Tratamento de erros.
- Modelagem do banco de dados.
- Boas práticas do Laravel.
- Clareza e organização dos commits.
