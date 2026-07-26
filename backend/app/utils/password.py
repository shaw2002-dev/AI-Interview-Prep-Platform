from passlib.context import CryptContext

pwd_context = CryptContext(
    schemes = ["bcrypt"],
    deprecated = "auto"
)

# Hash is used to store the password in the database, while verify is used to check if the provided password matches the stored hash.
def hash_password(password: str) -> str:
    return pwd_context.hash(password)

def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(
        plain_password,
        hashed_password
    )