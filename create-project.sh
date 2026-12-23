#!/usr/bin/env bash
#
# Cria e configura automaticamente um novo projeto Laravel.
# Uso:  ./create-project.sh <nome-do-projeto>
# Ex.:  ./create-project.sh blog
#
set -euo pipefail

PROJECT="${1:-}"

if [ -z "$PROJECT" ]; then
  echo "Uso: ./create-project.sh <nome-do-projeto>"
  echo "Exemplo: ./create-project.sh blog"
  exit 1
fi

# Nome válido: letras minúsculas, números, hífen e underline
if ! [[ "$PROJECT" =~ ^[a-z0-9][a-z0-9_-]*$ ]]; then
  echo "❌ Nome inválido. Use apenas letras minúsculas, números, hífen (-) e underline (_)."
  exit 1
fi

if [ -d "projects/$PROJECT" ]; then
  echo "❌ A pasta projects/$PROJECT já existe."
  exit 1
fi

echo "==> [1/6] Criando o projeto Laravel em projects/$PROJECT ..."
docker compose exec -T -u www-data app composer create-project laravel/laravel "$PROJECT"

echo "==> [2/6] Aguardando o MySQL ficar pronto ..."
until docker compose exec -T mysql mysqladmin ping -uroot -proot --silent >/dev/null 2>&1; do
  sleep 2
done

echo "==> [3/6] Criando o banco de dados '$PROJECT' ..."
docker compose exec -T mysql mysql -uroot -proot \
  -e "CREATE DATABASE IF NOT EXISTS \`$PROJECT\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

echo "==> [4/6] Configurando o .env do projeto ..."
docker compose exec -T -u www-data -e PROJECT="$PROJECT" app bash -c '
cd "$PROJECT" && sed -i -E \
  -e "s|^#? *APP_URL=.*|APP_URL=http://${PROJECT}.localhost|" \
  -e "s|^#? *DB_CONNECTION=.*|DB_CONNECTION=mysql|" \
  -e "s|^#? *DB_HOST=.*|DB_HOST=mysql|" \
  -e "s|^#? *DB_PORT=.*|DB_PORT=3306|" \
  -e "s|^#? *DB_DATABASE=.*|DB_DATABASE=${PROJECT}|" \
  -e "s|^#? *DB_USERNAME=.*|DB_USERNAME=root|" \
  -e "s|^#? *DB_PASSWORD=.*|DB_PASSWORD=root|" \
  -e "s|^#? *REDIS_HOST=.*|REDIS_HOST=redis|" \
  -e "s|^#? *REDIS_PORT=.*|REDIS_PORT=6379|" \
  -e "s|^#? *MAIL_MAILER=.*|MAIL_MAILER=smtp|" \
  -e "s|^#? *MAIL_HOST=.*|MAIL_HOST=mailhog|" \
  -e "s|^#? *MAIL_PORT=.*|MAIL_PORT=1025|" \
  -e "s|^#? *MAIL_USERNAME=.*|MAIL_USERNAME=null|" \
  -e "s|^#? *MAIL_PASSWORD=.*|MAIL_PASSWORD=null|" \
  .env
'

echo "==> [5/6] Limpando cache de configuração ..."
docker compose exec -T -u www-data -e PROJECT="$PROJECT" app \
  bash -c 'cd "$PROJECT" && php artisan config:clear >/dev/null 2>&1 || true'

echo "==> [6/6] Rodando as migrations ..."
docker compose exec -T -u www-data -e PROJECT="$PROJECT" app \
  bash -c 'cd "$PROJECT" && php artisan migrate --force'

echo ""
echo "✅ Projeto '$PROJECT' criado com sucesso!"
echo "🌐 Acesse:            http://$PROJECT.localhost"
echo "🗄️  Banco de dados:    $PROJECT  (usuário: root / senha: root)"
echo "📧 E-mails (MailHog): http://localhost:8025"
