---
name: verify
description: Build, launch, and drive the wedding invitation locally to verify changes end-to-end in the running app.
---

# Verificar cambios localmente

## Arranque

```bash
service postgresql start
# Si Postgres se queja de 'role "root" does not exist':
su postgres -c "createuser -s root"
bundle install
bin/rails db:prepare            # crea + siembra la base de desarrollo
bin/rails tailwindcss:build     # obligatorio, o las páginas fallan con "tailwind.css not present"
bin/rails server -p 3111        # correr en segundo plano, log a un archivo de scratch
```

La siembra crea la cuenta de los novios: `novios@boda.test` / `password`.

## Recorrido

- La invitación es `/`. El panel es `/admin`; el login es `/login`
  (NO `/users/sign_in` — `devise_for` usa `path: ""`, `sign_in: "login"`).
- No hay registro público: los invitados se crean al enviar el RSVP en `/confirmar`.
  Para probarlo con curl hay que sacar el `csrf-token` del `<meta>` de `/` y
  mandarlo como `authenticity_token`.
- Navegador: Playwright con `executablePath:
  '/opt/pw-browsers/chromium-1194/chrome-linux/chrome'` (instala playwright con
  npm en el scratchpad; el navegador ya viene en la imagen).
- Los formularios usan Turbo. `data-turbo-confirm` abre un `window.confirm`
  nativo — atiéndelo con `page.on('dialog', d => d.accept())` y engancha el
  handler ANTES de hacer click.
- Busca ids de registros con `bin/rails runner`, no raspando la UI.

## Paridad con CI

CI corre `bin/rubocop`, `bin/brakeman --no-pager` y `bin/rails test`.

- El binstub de brakeman fuerza `--ensure-latest`: sale con código 5 y SIN salida
  si existe una versión más nueva — se arregla con `bundle update brakeman`.
- Las advertencias aceptadas viven en `config/brakeman.ignore` (indexadas por
  fingerprint; los números de línea son informativos).
