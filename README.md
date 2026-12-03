# calm_mobile

La aplicación móvil para clientas de CALM (Costurando a la Medida): la clienta inicia sesión con su número de teléfono y NIP, agenda citas, consulta el estado de sus pedidos y edita su perfil.

La aplicación se comunica únicamente con la API de CALM (`/api/client/*`), utilizando el backend de Express del repositorio `CALM_web`, al igual que el panel de administración: Flutter → `/api/client/*` → backend → PostgreSQL. No lee ni escribe en las tablas de Supabase, no realiza llamadas RPC ni invoca Edge Functions. Supabase Auth únicamente mantiene la sesión de la clienta en el dispositivo (`Supabase.initialize`, `setSession`, `currentSession`, `signOut`): el inicio de sesión de la API devuelve un token de actualización (*refresh token*), la aplicación lo instala mediante `supabase_flutter` y cada solicitud incluye el token de acceso de la sesión en el encabezado `Authorization: Bearer <token>`.

El backend, las instrucciones para ejecutarlo y el contrato de la API se encuentran en `CALM_web`: consulta su [README](https://github.com/carrapido/CALM_web/blob/main/README.md) y la sección "API de la app de clientas" de [docs/api.md](https://github.com/carrapido/CALM_web/blob/main/docs/api.md#api-de-la-app-de-clientas).

## Ejecución del proyecto

En el emulador de Android, con el backend ejecutándose en la misma computadora:

1. Inicia el backend de `CALM_web` (`backend/`, `npm run dev`, consulta su README); escucha en el puerto 3000.
2. Crea `env/supabase.json` a partir de `env/supabase.example.json` con la URL de Supabase, la clave publicable y `API_URL=http://10.0.2.2:3000/api` (consulta [env/README.md](env/README.md)). Dentro del emulador, `10.0.2.2` corresponde a la computadora donde se está ejecutando el backend.
3. Inicia un emulador de Android y ejecuta la aplicación con ese archivo:

   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env/supabase.json
   ```

## Pruebas

```bash
flutter test
```

Las pantallas se prueban con fuentes de datos simuladas y el cliente de la API con un cliente HTTP simulado (`package:http/testing`), por lo que no se necesita el backend ni una conexión a Internet.
