import os 


class Settings:
    APP_NAME = os.getenv("APP_NAME", "FinnGuard Intelligence")
    APP_VERSION = "1.0.0"
    ENVIRONMENT = os.getenv("ENVIRONMENT", "development")

    settings = Settings()