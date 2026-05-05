from flask import Flask
from config import Config
from db import close_db


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)
    app.teardown_appcontext(close_db)

    from routes.auth import auth
    from routes.main import main
    from routes.gate import gate
    from routes.admin import admin
    from routes.api import api
    from routes.visitor import visitor
    from routes.payment import payment
    from routes.notifications import notify_bp
    from routes.navigation import nav_bp
    from scheduler import start_scheduler

    # register notifications
    app.register_blueprint(notify_bp)
    app.register_blueprint(nav_bp)
    

    for bp in (auth, main, gate, admin, api, visitor, payment):
        app.register_blueprint(bp)

    start_scheduler(app)

    return app


if __name__ == "__main__":
    create_app().run(debug=True, use_reloader=False, port=5000)