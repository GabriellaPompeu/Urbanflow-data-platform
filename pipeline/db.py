import os
from urllib.parse import quote_plus
from dotenv import load_dotenv
from sqlalchemy import create_engine, text 

# Uso pra carregar as variáveis q criei em .env
load_dotenv()

def get_engine():
    host = os.getenv("DB_HOST", "localhost")
    port = os.getenv("DB_PORT", "5432")
    dbname = os.getenv("DB_NAME", "urbanflow")
    user = os.getenv("DB_USER", "postgres")
    password = os.getenv("DB_PASSWORD")

    if not password: raise ValueError("DB_PASSWORD não encontrada, verificar o .env")

    # Codifico a senha
    password_encoded = quote_plus(password)

    url = f"postgresql+psycopg://{user}:{password_encoded}@{host}:{port}/{dbname}"
    return create_engine(url, pool_pre_ping=True)

if __name__ == "__main__":
    engine = get_engine()
    with engine.connect() as conn:
        versao = conn.execute(text("SELECT version();")).scalar()
        print("Conexão estabelecida")
        print(versao)