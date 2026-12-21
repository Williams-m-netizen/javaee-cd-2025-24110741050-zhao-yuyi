import os

class Config:
    # 本地开发使用默认值；生产部署请设置环境变量 SECRET_KEY 覆盖
    SECRET_KEY = os.environ.get('SECRET_KEY', 'office-supplies-secret-key-2024')
    SQLALCHEMY_DATABASE_URI = os.environ.get('DATABASE_URL', 'sqlite:///office_supplies.db')
    SQLALCHEMY_TRACK_MODIFICATIONS = False
