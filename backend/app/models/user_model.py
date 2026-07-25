# pydantic is a data validation and settings management library for Python, based on Python type annotations. 
# It allows you to define data models with type hints and automatically validates the data against those types.

from pydantic import BaseModel,EmailStr, Field
from typing import Optional 

class User(BaseModel):
    full_name: str = Field(..., min_length=2,) # Here, we are specifying that the full_name field must be at least 2 characters long and maximum of 50 characters long.The "..." indicates that this field is required.
    email: EmailStr  # EmailStr is a special type provided by Pydantic that validates the email format.
    password: str = Field(..., min_length=8) # Here, we are specifying that the password must be at least 8 characters long.