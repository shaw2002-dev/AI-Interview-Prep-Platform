# Motor is an official asynchronous MongoDB driver for python
from motor.motor_asyncio import AsyncIOMotorClient

# Load the MongoDB connection URL and database name from the configuration file
from app.core.config import MONGODB_URI, DATABASE_NAME

client = AsyncIOMotorClient(MONGODB_URI)

db = client[DATABASE_NAME]