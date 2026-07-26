from datetime import datetime, timedelta
from jose import JWTError, jwt  #jwt help us create and decode tokens and JWTError detects invalid tokens

from app.core.config import (
    SECRET_KEY,
    ALGORITHM,
    ACCESS_TOKEN_EXPIRE
)

def create_access_token(data: dict) -> str:
    
    # copy the data dictionary to avoid modifying the original data
    to_encode = data.copy() 
    
    expire = datetime.utcnow() + timedelta(
        minutes = ACCESS_TOKEN_EXPIRE
    )
    
    to_encode.update({"exp": expire})
    
    encoded_jwt = jwt.encode(
        to_encode,
        SECRET_KEY,
        algorithm = ALGORITHM
    )
    
    return encoded_jwt

def verify_access_token(token: str):
    try:
        payload = jwt.decode(
            token,
            SECRET_KEY, # Secret key is used to decode the token, it should be kept secret and not shared with anyone
            algorithms = [ALGORITHM] # Ensures that the token was encoded using the same algorithm as specified in the config file
        )
        
        return payload
    
    except JWTError:
        return None