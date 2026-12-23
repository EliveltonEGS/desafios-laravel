# Ambiente Docker para múltiplos projetos Laravel

Um único `docker-compose.yml` e um único `Dockerfile` que rodam **quantos projetos Laravel você quiser** ao mesmo tempo. Cada projeto vira uma pasta dentro de `projects/` e é acessado por um subdomínio `.localhost` — sem precisar mexer na configuração do nginx a cada projeto novo.

**Inclui:** PHP 8.4 · Nginx · MySQL 8.4 · phpMyAdmin · Redis · MailHog · Composer · Node 22

---

## 📁 Estrutura

```
laravel-multi-docker/
├── docker-compose.yml       # todos os serviços
├── Dockerfile               # imagem do PHP 8.4
├── create-project.sh        # cria um projeto Laravel novo (automático)
├── .env                     # UID/GID do seu usuário
├── nginx/
│   └── default.conf         # roteamento dinâmico por subdomínio
├── php/
│   └── local.ini            # ajustes de PHP para desenvolvimento
└── projects/                # << SEUS PROJETOS LARAVEL FICAM AQUI >>
    ├── blog/
    ├── loja/
    └── ...
```

---

## ✅ Pré-requisitos

- **Docker** e **Docker Compose** instalados ([Docker Desktop](https://www.docker.com/products/docker-desktop/) no Windows/macOS já vem com os dois).

---

## 🚀 Como subir o ambiente

**1. Ajuste o seu UID/GID** (evita problemas de permissão nos arquivos).
No Linux/macOS, descubra os seus valores e coloque no arquivo `.env`:

```bash
id -u    # -> UID
id -g    # -> GID
```

Edite o `.env` se forem diferentes de `1000` (no Windows/WSL2 pode deixar `1000`).

**2. Suba os containers** (a primeira vez faz o build da imagem e demora alguns minutos):

```bash
docker compose up -d --build
```

**3. Confirme que está tudo no ar:**

```bash
docker compose ps
```

Acesse **http://localhost** — deve aparecer a mensagem de boas-vindas do ambiente.

> Nas próximas vezes, para subir basta `docker compose up -d` (sem o `--build`).

---

## 🆕 Como criar um novo projeto Laravel

### Opção A — Automática (recomendada)

Com o ambiente no ar, rode o script passando o nome do projeto:

```bash
./create-project.sh blog
```

Isso faz **tudo** sozinho: cria o projeto, cria o banco de dados, ajusta o `.env` (banco, Redis e e-mail) e roda as migrations. Ao final, ele mostra o link de acesso.

> Na primeira vez, dê permissão de execução: `chmod +x create-project.sh`

### Opção B — Manual (passo a passo)

**1. Crie o projeto** dentro do container:

```bash
docker compose exec -u www-data app composer create-project laravel/laravel blog
```

**2. Crie o banco de dados** com o mesmo nome:

```bash
docker compose exec mysql mysql -uroot -proot -e "CREATE DATABASE blog;"
```

**3. Edite o `.env`** do projeto em `projects/blog/.env` com estes valores:

```dotenv
APP_URL=http://blog.localhost

DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=blog
DB_USERNAME=root
DB_PASSWORD=root

REDIS_HOST=redis
REDIS_PORT=6379

MAIL_MAILER=smtp
MAIL_HOST=mailhog
MAIL_PORT=1025
MAIL_USERNAME=null
MAIL_PASSWORD=null
```

> ⚠️ Repare que `DB_HOST` é **`mysql`** e `REDIS_HOST` é **`redis`** (os nomes dos serviços no Docker), **não** `localhost`.

**4. Rode as migrations:**

```bash
docker compose exec -u www-data app bash -c "cd blog && php artisan migrate"
```

Pronto! Acesse **http://blog.localhost**.

---

## 🌐 Como acessar cada projeto e os serviços

| Serviço | Endereço | Login |
|---|---|---|
| **Projetos Laravel** | `http://NOME.localhost` | ex.: http://blog.localhost |
| **phpMyAdmin** | http://localhost:8080 | usuário `root` · senha `root` |
| **MailHog** (webmail) | http://localhost:8025 | — |
| **MySQL** (DBeaver, TablePlus…) | `localhost:3306` | usuário `root` · senha `root` |
| **Redis** | `localhost:6379` | sem senha |

O nome do subdomínio é **o nome da pasta** dentro de `projects/`. Criou `projects/loja`? Acesse `http://loja.localhost`.

> **Os subdomínios `.localhost` funcionam automaticamente** no Chrome, Edge e Firefox (não precisa editar `hosts`).
> Se usar **Safari** ou algum navegador que não resolva, adicione a linha ao seu arquivo hosts:
> - Linux/macOS: `/etc/hosts` · Windows: `C:\Windows\System32\drivers\etc\hosts`
> ```
> 127.0.0.1  blog.localhost
> ```

---

## 🛠️ Comandos úteis

Rode comandos **dentro do container**, sempre entrando primeiro na pasta do projeto. Troque `blog` pelo nome do seu projeto.

```bash
# Artisan
docker compose exec -u www-data app bash -c "cd blog && php artisan migrate"
docker compose exec -u www-data app bash -c "cd blog && php artisan make:controller SiteController"

# Composer
docker compose exec -u www-data app bash -c "cd blog && composer require laravel/breeze"

# Tinker
docker compose exec -u www-data app bash -c "cd blog && php artisan tinker"

# Fila (queue worker) usando Redis
docker compose exec -u www-data app bash -c "cd blog && php artisan queue:work"
```

**Dica:** para não digitar tudo isso toda hora, entre no container e trabalhe de dentro dele:

```bash
docker compose exec -u www-data app bash
# agora, dentro do container:
cd blog
php artisan migrate
composer require ...
```

**Atalho (opcional):** adicione ao seu `~/.bashrc` ou `~/.zshrc`:

```bash
alias dphp='docker compose exec -u www-data app'
# uso:  dphp bash -c "cd blog && php artisan migrate"
```

---

## 🎨 Assets (Vite / npm)

Para compilar o front-end de um projeto:

```bash
# instalar dependências e compilar para produção
docker compose exec -u www-data app bash -c "cd blog && npm install && npm run build"
```

Para usar o **hot reload** (`npm run dev`) — **um projeto por vez** — ajuste o `vite.config.js` do projeto para o Vite escutar fora do container:

```js
export default defineConfig({
  // ...
  server: {
    host: '0.0.0.0',
    hmr: { host: 'localhost' },
  },
});
```

E rode:

```bash
docker compose exec -u www-data app bash -c "cd blog && npm run dev"
```

A porta `5173` já está exposta no `docker-compose.yml`.

---

## ⚡ Usar Redis para cache, sessão e filas (opcional)

Por padrão o Laravel usa o banco. Para usar o Redis, ajuste o `.env` do projeto:

```dotenv
CACHE_STORE=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis
```

Depois: `docker compose exec -u www-data app bash -c "cd blog && php artisan config:clear"`

---

## 📧 E-mails (MailHog)

Com o `.env` já configurado (`MAIL_HOST=mailhog`, `MAIL_PORT=1025`), **todo e-mail enviado pela aplicação é capturado pelo MailHog** em vez de sair de verdade. Veja todos em **http://localhost:8025**.

> Prefere algo mais moderno? O [Mailpit](https://mailpit.axllent.org/) é um substituto direto: troque a imagem `mailhog/mailhog` por `axllent/mailpit` no `docker-compose.yml` (as portas `1025` e `8025` são as mesmas).

---

## 🗄️ Banco de dados

- **Um banco por projeto** — o script já cria automaticamente. Manualmente:
  ```bash
  docker compose exec mysql mysql -uroot -proot -e "CREATE DATABASE nome_do_banco;"
  ```
- Acesse tudo pelo **phpMyAdmin** (http://localhost:8080) ou por um cliente externo apontando para `localhost:3306`.
- Os dados ficam salvos no volume `mysql_data` e **persistem** mesmo parando os containers.

---

## 🧯 Solução de problemas

**A porta 80 já está em uso** (Apache/IIS/outro serviço)
Troque a porta do nginx no `docker-compose.yml`, por ex. `"8000:80"`, e acesse `http://blog.localhost:8000`.

**Erro "File not found" ao abrir o projeto**
Confirme que a pasta existe em `projects/NOME/public` e que o nome da URL é igual ao da pasta. Depois: `docker compose restart nginx`.

**Permissão negada em `storage/` ou `bootstrap/cache`**
Ajuste o dono dos arquivos dentro do container:
```bash
docker compose exec app chown -R www-data:www-data /var/www/blog/storage /var/www/blog/bootstrap/cache
```
Se persistir, confira se o `UID`/`GID` no `.env` batem com o seu (`id -u`, `id -g`) e refaça o build: `docker compose up -d --build`.

**`NOME.localhost` não abre**
Use Chrome/Firefox/Edge (resolvem sozinho) ou adicione a entrada no arquivo `hosts` (veja a seção de acesso acima).

**Erro de conexão com o banco**
Lembre que dentro do Docker o host do banco é `mysql` (não `localhost` nem `127.0.0.1`). O mesmo vale para `redis` e `mailhog`.

---

## 🛑 Parar e limpar

```bash
docker compose stop            # para os containers (mantém tudo)
docker compose down            # remove os containers (mantém o banco no volume)
docker compose down -v         # remove containers E apaga o banco de dados
```
