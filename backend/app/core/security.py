from fastapi import Depends, HTTPException, status
from datetime import datetime, timedelta
from jose import JWTError, jwt  #jwt help us create and decode tokens and JWTError detects invalid tokens
# OAuth2PasswordBearer is used to extract the token from the request header and validate it.
from fastapi.security import OAuth2PasswordBearer
from app.database.mongodb import db

from app.core.config import (
    SECRET_KEY,
    ALGORITHM,
    ACCESS_TOKEN_EXPIRE
)

oauth2_scheme = OAuth2PasswordBearer(
    tokenUrl = "/auth/login" # this is the endpoint where the user will send their username and password to get a token.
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
    
# async is used here because we are making a database call to get the user from the database, which is an I/O operation and can take some time to complete. 
# Using async allows other requests to be processed while waiting for the database call to complete.
async def get_current_user( 
    token: str = Depends(oauth2_scheme) #it removes Bearer automatically from the token and passes the token to the function.
):
    payload = verify_access_token(token)
    
    if payload is None:
        raise HTTPException(
            status_code = status.HTTP_401_UNAUTHORIZED,
            detail = "Invalid or expired token."
        )
        
    email = payload.get("sub") #sub is a standard claim in JWT that represents the subject of the token, which in this case is the user's email.
    
    if email is None:
        raise HTTPException(
            status_code = status.HTTP_401_UNAUTHORIZED,
            detail = "Invalid token payload."
        )
        
    user = await db.users.find_one(
        {"email": email}
        )
    
    if user is None:
        raise HTTPException(
            status_code = status.HTTP_401_UNAUTHORIZED,
            detail = "User not found."
        )
        
    return user