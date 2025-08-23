#!/usr/bin/python
# -*- coding: utf8 -*-

import os
import logging
import tools
from models import User
from constants import USER as USER_CONST


def _env_bool(name, default=False):
    val = os.getenv(name)
    if val is None:
        return default
    return str(val).lower() in ["1", "true", "yes", "on"]


def enabled():
    # Only honor dev auth on dev server; never in production
    return tools.on_dev_server() and _env_bool("DEV_AUTH_ENABLED", True)


def get_dev_profile():
    name = os.getenv("DEV_AUTH_NAME", "Dev User")
    email = os.getenv("DEV_AUTH_EMAIL", "dev@example.com")
    admin = _env_bool("DEV_AUTH_ADMIN", True)
    return {
        "name": name,
        "email": email,
        "admin": admin,
        "user_id": "dev-{}".format(email.split("@")[0])
    }


def ensure_dev_user(handler):
    """Fetch or create the dev user and seed the session.

    Returns a models.User instance or None.
    """
    profile = get_dev_profile()
    email = profile["email"]
    name = profile["name"]
    user = User.GetByEmail(email, create_if_missing=True, name=name)
    if user:
        try:
            if profile["admin"] and user.level != USER_CONST.ADMIN:
                user.level = USER_CONST.ADMIN
                user.put()
        except Exception as e:
            logging.debug("Failed to update dev user level: %s" % e)
        # Put user into session for downstream handlers
        handler.update_session_user(user)
    return user


