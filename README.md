```py
python -m venv venv
```

```py
python -m uvicorn main:app --reload
```

```bash
docker-compose up --build
```

```bash
docker system prune -a --volumes --force
docker builder prune --all
```

```bash
docker system prune -a --volumes --force && \
docker builder prune --all --force && \
docker image prune -a --force && \
docker container prune --force && \
docker volume prune --force && \
docker network prune --force
```