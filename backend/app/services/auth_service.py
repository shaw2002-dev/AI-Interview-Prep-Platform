
from fastapi import HTTPException, status

from app.database.mongodb import db
from app.schemas.auth_schema import SignupRequest

from app.utils.password import (
    hash_password,
    verify_password
)

from app.core.security import create_access_token


class AuthService:

    @staticmethod
    async def signup(user: SignupRequest):
        # Check if the user already exists
        existing_user = await db.users.find_one(
            {"email": user.email}
        )

        if existing_user:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Email already registered."
            )

        # Hash the password before storing it
        hashed_password = hash_password(user.password)

        # Create a new user document
        new_user = {
            "full_name": user.full_name,
            "email": user.email,
            "password": hashed_password
        }

        await db.users.insert_one(new_user)

        return {
            "message": "User created successfully"
        }

    @staticmethod
    async def login(email: str, password: str):
        # Check if the user exists
        existing_user = await db.users.find_one(
            {"email": email}
        )

        if not existing_user:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid email or password."
            )

        # Verify the password
        password_valid = verify_password(
            password,
            existing_user["password"]
        )

        if not password_valid:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid email or password."
            )

        # Create an access token
        token = create_access_token(
            {
                "sub": existing_user["email"]
            }
        )

        return {
            "access_token": token,
            "token_type": "bearer"
        }

    @staticmethod
    async def change_password(
        current_user: dict,
        current_password: str,
        new_password: str
    ):
        # Find the authenticated user
        existing_user = await db.users.find_one(
            {"email": current_user["email"]}
        )

        if not existing_user:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="User not found."
            )

        # Verify the current password
        password_valid = verify_password(
            current_password,
            existing_user["password"]
        )

        if not password_valid:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Current password is incorrect."
            )

        # Prevent reusing the current password
        if current_password == new_password:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="New password must be different from the current password."
            )

        # Hash the new password
        hashed_password = hash_password(new_password)

        # Update the password in MongoDB
        await db.users.update_one(
            {"email": current_user["email"]},
            {
                "$set": {
                    "password": hashed_password
                }
            }
        )

        return {
            "message": "Password changed successfully."
        }
