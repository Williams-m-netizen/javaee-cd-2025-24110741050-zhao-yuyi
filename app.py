import os
from flask import Flask
from flask_login import LoginManager
from config import Config
from models import db, User

login_manager = LoginManager()
login_manager.login_view = 'auth.login'
login_manager.login_message = '请先登录'

def create_app(config_class=Config):
    if hasattr(config_class, 'check'):
        config_class.check()
    app = Flask(__name__)
    app.config.from_object(config_class)
    
    # 初始化扩展
    db.init_app(app)
    login_manager.init_app(app)
    
    @login_manager.user_loader
    def load_user(user_id):
        return db.session.get(User, int(user_id))
    
    # 注册蓝图
    from routes.auth import bp as auth_bp
    from routes.main import bp as main_bp
    from routes.supplies import bp as supplies_bp
    from routes.inventory import bp as inventory_bp
    from routes.purchase import bp as purchase_bp
    from routes.requisition import bp as requisition_bp
    from routes.approval import bp as approval_bp
    
    app.register_blueprint(auth_bp)
    app.register_blueprint(main_bp)
    app.register_blueprint(supplies_bp, url_prefix='/supplies')
    app.register_blueprint(inventory_bp, url_prefix='/inventory')
    app.register_blueprint(purchase_bp, url_prefix='/purchase')
    app.register_blueprint(requisition_bp, url_prefix='/requisition')
    app.register_blueprint(approval_bp, url_prefix='/approval')

    # 健康检查端点（实验七部署加固）
    from healthz import register_healthz
    register_healthz(app, db)
    
    # 上下文处理器 - 注入当前用户到模板
    @app.context_processor
    def inject_user():
        from flask_login import current_user
        return {'current_user': current_user}
    
    # 创建所有表
    with app.app_context():
        db.create_all()
    
    return app

if __name__ == '__main__':
    app = create_app()
    app.run(debug=False, host='0.0.0.0', port=5000)
