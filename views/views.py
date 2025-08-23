import django_version
import authorized
import handlers
import tools
import dev_auth


class App(handlers.BaseRequestHandler):
    @authorized.role()
    def get(self, *args, **kwargs):
        from settings.secrets import G_MAPS_API_KEY
        # gmods = {
        #   "modules": [
        #   ]
        # }
        d = kwargs.get('d')
        d['constants'] = {
            'dev': tools.on_dev_server()
        }
        # Inject bootstrap user; when dev auth is enabled, ensure the dev user is present
        if dev_auth.enabled() and not self.user:
            self.user = dev_auth.ensure_dev_user(self)
        d['alt_bootstrap'] = {
            "UserStore": {
                'user': self.user.json(is_self=True) if self.user else None
            }
        }
        # d['gautoload'] = urllib.quote_plus(json.dumps(gmods).replace(' ',''))
        d['gmap_api_key'] = G_MAPS_API_KEY
        self.render_template("index.html", **d)


class DevAuthHandlers(handlers.BaseRequestHandler):
    def login_page(self):
        # When dev auth is enabled, auto-login and redirect to /app/about
        if dev_auth.enabled():
            if not self.session.get('user'):
                dev_auth.ensure_dev_user(self)
            self.redirect('/app/about')
        else:
            # Fallback: redirect to default app login
            self.redirect('/app/login')

    def dev_login(self):
        if dev_auth.enabled():
            dev_auth.ensure_dev_user(self)
            cont = self.request.get('continue') or '/app/about'
            self.redirect(cont)
        else:
            self.set_response(success=False, message="Dev auth disabled", status=400)

    def dev_logout(self):
        if dev_auth.enabled():
            self.signout()
            self.redirect('/app/login')
        else:
            self.set_response(success=False, message="Dev auth disabled", status=400)

