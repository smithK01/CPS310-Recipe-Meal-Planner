FROM python:3.12-slim
WORKDIR /app

# The CLI uses the standard library. Only the tests need pytest.
COPY app.py recipe_utils.py config.json recipes.json ./
USER 10001:10001
CMD ["python", "-B", "app.py"]
