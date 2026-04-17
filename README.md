# MotorTrack

Control de gastos, mantenimiento y recordatorios para motos, carros, taxis y vehiculos de carga.

## Setup rapido

### 1. Configura Supabase

1. Crea o abre tu proyecto en Supabase.
2. Ve a `SQL Editor > New query`.
3. Ejecuta `supabase_schema.sql`.
4. Si quieres administrar catalogo propio, ejecuta tambien `supabase_vehicle_catalog.sql`.
5. En `Settings > API`, copia `Project URL` y `anon public key`.

### 2. Configura credenciales

La app ya soporta `dart-define`, que es lo recomendado para release:

```bash
flutter run ^
  --dart-define=SUPABASE_URL=https://TU_PROJECT_ID.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

Si no usas `dart-define`, puedes dejar los valores por defecto en `lib/core/constants/supabase_config.dart`.

### 3. Corre la app

```bash
flutter pub get
flutter run
```

## Funcionalidades principales

- Login y registro con Supabase Auth
- Multiples vehiculos por usuario
- Tipos diferenciados: moto, carro, taxi, pickup, camion, doble troque y mula
- Catalogo hibrido: semilla local + Supabase + apoyo de API externa
- Gastos separados por tipo de vehiculo
- Recordatorios por kilometraje y por tiempo
- Estadisticas por vehiculo
- Solicitud de eliminacion de cuenta desde la app

## Publicacion Android

### Firma release

1. Genera tu keystore.
2. Crea `android/key.properties` usando `android/key.properties.example` como base.
3. El proyecto ya toma esa configuracion automaticamente en release.

### App Bundle

```bash
flutter build appbundle --release
```

## Variables recomendadas para release

```bash
--dart-define=SUPABASE_URL=...
--dart-define=SUPABASE_ANON_KEY=...
--dart-define=SUPPORT_EMAIL=...
--dart-define=PRIVACY_POLICY_URL=...
--dart-define=ACCOUNT_DELETION_URL=...
```

## Notas para Play Store

- Define un `applicationId` final antes de publicar.
- Configura icono final.
- Sube una politica de privacidad publica.
- Como la app permite crear cuenta, deja activa la opcion de solicitud de eliminacion de cuenta dentro de la app.
