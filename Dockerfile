FROM python:3.13-slim AS app
WORKDIR /srv
COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ app/
USER 10001:10001
EXPOSE 5000
CMD ["python", "-m", "app.app"]

FROM app AS tests
COPY tests/ tests/
RUN python -m unittest discover -s tests -v

FROM app AS runtime
