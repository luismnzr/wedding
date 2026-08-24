# Invitación de boda

Invitación de boda en una sola página, con confirmación de asistencia (RSVP).
Cada persona que confirma queda **registrada como invitada** en la base de datos,
y los novios administran la lista desde un panel privado.

Construida sobre la base de [Eclipse](https://github.com/luismnzr/eclipse-v1)
(Rails + Hotwire + Tailwind + ViewComponent), reducida a lo que una invitación
necesita.

---

## Qué hace

**Para los invitados** — una página pública (`/`):

- Nombres de los novios, fecha y cuenta regresiva en vivo.
- Detalles de la ceremonia y la recepción, código de vestimenta y enlace a mapas.
- Formulario de confirmación: nombre, email, teléfono, asistencia (sí / no),
  número de personas, restricciones alimentarias y un mensaje.
- Confirmar registra a la persona como invitada y le envía un correo de confirmación.
- Volver a enviar el formulario con el mismo email **actualiza** la respuesta —
  no crea un duplicado y no exige iniciar sesión.
- Después de la fecha límite el formulario se cierra solo.

**Para los novios** — panel privado (`/admin`):

- Resumen: confirmados, asistentes totales (incluye acompañantes), ausencias y
  cuántos reportaron restricciones alimentarias.
- Lista de invitados con búsqueda y filtros (confirmados / no asisten / sin responder).
- Ver, editar y eliminar invitados y sus respuestas.
- Exportar la lista completa a CSV.
- Editar toda la invitación (nombres, fecha, lugares, horarios, vestimenta,
  contacto, mensaje) sin tocar código.

---

## Modelo de datos

Tres tablas:

| Tabla              | Para qué                                                                  |
| ------------------ | ------------------------------------------------------------------------- |
| `users`            | Personas. `role` es `guest` o `admin`. Los invitados se crean al confirmar. |
| `rsvps`            | Una respuesta por invitado: asistencia, número de personas, notas, mensaje. |
| `wedding_settings` | Pares clave/valor con todo lo editable de la invitación.                   |

Los invitados nunca eligen contraseña: se les genera una aleatoria para satisfacer
a Devise y jamás necesitan iniciar sesión. Solo los novios entran al panel.

---

## Puesta en marcha

```bash
bundle install
bin/rails db:prepare          # crea, migra y siembra
bin/rails tailwindcss:build   # necesario, o las páginas fallan con "tailwind.css not present"
bin/dev                       # servidor + watcher de Tailwind
```

La siembra crea la cuenta de administrador y rellena la invitación con datos de
ejemplo. Para un despliegue real:

```bash
ADMIN_EMAIL=novios@tudominio.com ADMIN_PASSWORD='una-contraseña-larga' bin/rails db:seed
```

Sin esas variables se usa `novios@boda.test` / `password` — **cámbialas antes de
publicar**.

Después de sembrar, entra a `/login` y ajusta todo en `/admin/settings`.

---

## Configuración

| Variable                  | Para qué                                              |
| ------------------------- | ----------------------------------------------------- |
| `DATABASE_URL`            | PostgreSQL.                                           |
| `ADMIN_EMAIL`             | Cuenta de los novios al sembrar.                      |
| `ADMIN_PASSWORD`          | Contraseña de esa cuenta al sembrar.                  |
| `MAILER_FROM_ADDRESS`     | Remitente de los correos de confirmación.             |
| `POSTMARK_API_TOKEN`      | Envío de correo en producción.                        |
| `RAILS_MASTER_KEY`        | Credenciales de Rails.                                |

Todo lo demás (nombres, fecha, lugares, horarios) se edita desde `/admin/settings`,
no con variables de entorno.

---

## Pruebas

```bash
bin/rails test      # suite completa
bin/rubocop         # estilo
bin/brakeman        # seguridad
```

Las tres corren en CI en cada push y pull request.

## Despliegue

`Procfile` levanta Puma y corre las migraciones en cada release — un solo dyno web,
sin worker ni Redis: el único trabajo en segundo plano es el correo de confirmación
y usa el adaptador `:async` de Active Job.
