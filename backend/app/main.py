from fastapi import FastAPI

app = FastAPI(
    title = "AI Interview Preparation Platform API",
    version = "1.0.0",
    description = "Backend APIs for the AI Interview Preparation Platform"
)

# Root endpoint, 
# @app.get is called a decorator, it tells FastAPI that the function immediately following is to be registered as handling requests that go to the path specified ("/" in this case).
# The function name can be anything you want, but it is common to use "root" for the root endpoint. 
# The function must be async and return a dictionary, which will be converted to JSON and sent back to the client.
@app.get("/")

async def root():
    return {
        "message": "Welcome to AI Interview Preparation Platform API",
        "status": "Backend Running Successfully"
    }