Local dev repro

1) Clean and rebuild

```powershell
docker compose down -v
docker compose up --build
```

2) Open

- App: `http://flowdashclone.localdev:8080/`
- DevAppServer Admin: `http://flowdashclone.localdev:8000/`

3) Dev login (no Google OAuth)

Open:
`http://flowdashclone.localdev:8080/_ah/login?email=dev%40example.com&admin=on&action=Login&continue=/app/`

4) Sanity checks

```powershell
Invoke-WebRequest http://flowdashclone.localdev:8080/src/build.js -Method Head | Select StatusCode
Invoke-WebRequest http://flowdashclone.localdev:8080/static/flow.css -Method Head | Select StatusCode
(Invoke-WebRequest http://flowdashclone.localdev:8080/app/).Content | Select-String "alt_bootstrap"
```

Notes

- HTML routes (`/`, `/app/*`) are proxied to the backend for template injection.
- Static assets (`/src/*`, `/static/*`) are served by Nginx from `./dist`.
- Service workers are disabled automatically on `flowdashclone.localdev`.
- If redirects drop the port, Nginx rewrites to `flowdashclone.localdev:8080`.


