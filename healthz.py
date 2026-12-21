# -*- coding: utf-8 -*-
"""健康检查路由（实验七加固项）。

用法：把下面两个 import 与 healthz() 函数复制到 app.py 的 create_app() 内、
return app 之前；或直接复制整个函数体并确保 Flask 应用实例名为 app。

验证：
    curl http://127.0.0.1:5000/healthz
    {"status":"ok","db":true,"app":"office-supplies-management"}
"""
from sqlalchemy import text


def register_healthz(app, db):
    @app.route('/healthz')
    def healthz():
        try:
            db.session.execute(text('SELECT 1'))
            db_ok = True
        except Exception:
            db_ok = False
        return ({'status': 'ok' if db_ok else 'degraded',
                 'db': db_ok,
                 'app': 'office-supplies-management'},
                200 if db_ok else 503)
