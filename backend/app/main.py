from fastapi import FastAPI

from fastapi.middleware.cors import CORSMiddleware
from app.routes.auth import router as auth_router
from app.routes.users import router as users_router
from app.routes.interviews import(
    router as interview_router
)
from app.routes.resumes import(
    router as resume_router
)

from app.routes.dashboard import(
    router as dashboard_router
)

from app.routes.progress import(
    router as progress_router
)

from app.routes.recommendations import(
    router as recommendation_router
)

app = FastAPI(
    title = "AI Interview Preparation Platform API",
    version = "1.0.0",
    description = "Backend APIs for the AI Interview Preparation Platform"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5000",
        "http://localhost:7357",
        "http://127.0.0.1:5000",
        "http://127.0.0.1:7357",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
<<<<<<< HEAD

=======
>>>>>>> 0867240 (Configure CORS for Flutter web)

app.include_router(auth_router)
app.include_router(users_router)
app.include_router(interview_router)
app.include_router(resume_router)
app.include_router(dashboard_router)
app.include_router(progress_router)
app.include_router(recommendation_router)
# @app.get is called a decorator, it tells FastAPI that the function immediately following is to be registered as handling requests that go to the path specified ("/" in this case).
# The function name can be anything you want, but it is common to use "root" for the root endpoint. 
# The function must be async and return a dictionary, which will be converted to JSON and sent back to the client.
@app.get("/")

async def root():
    return {
        "message": "Welcome to AI Interview Preparation Platform API",
        "status": "Backend Running Successfully"
    }