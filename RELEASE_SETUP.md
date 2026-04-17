# Cierre de Release - MotorTrack

## 1. Elegir paquete final

Antes de publicar, decide el `applicationId` definitivo.

Hoy sigue en:

- `android/app/build.gradle.kts`
- `android/app/src/main/kotlin/com/example/motortrack/MainActivity.kt`

## 2. Crear firma de subida

1. Genera tu keystore.
2. Crea `android/key.properties` desde `android/key.properties.example`.
3. Vuelve a correr el build release.

## 3. Configurar variables reales

Usa `dart-define` para release:

```bash
flutter build appbundle --release ^
  --dart-define=SUPABASE_URL=... ^
  --dart-define=SUPABASE_ANON_KEY=... ^
  --dart-define=SUPPORT_EMAIL=... ^
  --dart-define=PRIVACY_POLICY_URL=... ^
  --dart-define=ACCOUNT_DELETION_URL=...
```

## 4. Actualizar Supabase

Ejecuta otra vez:

- `supabase_schema.sql`
- `supabase_vehicle_catalog.sql`

## 5. Documentos para Play Console

- politica de privacidad publica
- correo de soporte
- capturas
- ficha corta y larga
- Data safety
- App content

## 6. Build final

El bundle generado queda en:

`build/app/outputs/bundle/release/app-release.aab`
