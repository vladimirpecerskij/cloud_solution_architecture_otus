FROM python:3.11-slim

RUN useradd --create-home --shell /bin/bash appuser
WORKDIR /home/appuser/app
COPY main.py .
USER appuser

CMD ["python3", "-c", "import main; print(main.handler({}, None))"]
