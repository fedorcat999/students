# FastAPI CI/CD with Docker, Terraform, and GitHub Actions

Вебзастосунок на **FastAPI**, упакований у Docker та автоматично розгорнутий на віртуальному сервері **AWS EC2** (`t3.micro`, регіон `eu-north-1`) за допомогою **Terraform** і **GitHub Actions**.

## Призначення та архітектура

Проєкт демонструє повний цикл автоматичної доставки застосунку:
1. Код застосунку FastAPI та `Dockerfile` зберігаються в репозиторії.
2. При кожному `push` у гілку `main` запускається workflow GitHub Actions (`.github/workflows/deploy.yml`).
3. GitHub Actions збирає Docker-образ застосунку та публікує його в **Docker Hub** (`fedorcat1001001010/fedir-app:latest`).
4. **Terraform** створює/оновлює інфраструктуру в AWS (`eu-north-1`): Security Group (`fedir-app-sg-v2`) із відкритими портами `22` (SSH) та `8000` (HTTP) і EC2-інстанс (`t3.micro`).
5. Через `user_data` на інстансі встановлюється Docker, завантажується свіжий образ із Docker Hub і запускається контейнер `fedir-app` на порту `8000:8000`.
6. Workflow перевіряє доступність сервісу через ендпоінт `/health` за публічною IP-адресою інстанса.

## Локальний запуск у Docker

Перед деплоєм застосунок можна зібрати та перевірити локально:

```bash
# Збірка образу
docker build -t fedir-app:local .

# Запуск контейнера локально
docker run -d --name fedir-app-local -p 8000:8000 fedir-app:local

# Перевірка стану та health-ендпоінта
docker ps
curl -i http://localhost:8000/health
