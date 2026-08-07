import os
from dotenv import load_dotenv

# Read the .env file and load the environment variables

load_dotenv()

# Get the environment variables
 
MONGODB_URI = os.getenv("MONGODB_URI")

DATABASE_NAME = os.getenv("DATABASE_NAME")

SECRET_KEY = os.getenv("SECRET_KEY")

ALGORITHM = os.getenv("ALGORITHM")

ACCESS_TOKEN_EXPIRE = int(os.getenv("ACCESS_TOKEN_EXPIRE"))

ML_API = os.getenv("ML_API")