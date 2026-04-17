# MotorTrack - Checklist de salida

## Producto

- [ ] Probar registro, login y logout en dispositivo real
- [ ] Crear al menos un vehiculo por tipo clave: carro, moto, camion, taxi
- [ ] Registrar combustible, mantenimiento, documentos y operacion
- [ ] Validar alertas urgentes, proximas y al dia
- [ ] Validar solicitud de eliminacion de cuenta desde `Cuenta y Privacidad`
- [ ] Revisar textos, errores y estados vacios

## Supabase

- [ ] Confirmar proyecto final de produccion
- [ ] Ejecutar `supabase_schema.sql`
- [ ] Ejecutar `supabase_vehicle_catalog.sql`
- [ ] Confirmar RLS por usuario
- [ ] Confirmar tabla `account_deletion_requests`

## Release Android

- [ ] Definir `applicationId` final
- [ ] Crear `android/key.properties` desde `android/key.properties.example`
- [ ] Generar keystore de subida
- [ ] Generar icono final
- [ ] Correr `flutter build appbundle --release`
- [ ] Probar el `.aab` o APK release en dispositivo real

## Play Console

- [ ] Activar Play App Signing
- [ ] Cargar politica de privacidad publica
- [ ] Definir correo de soporte
- [ ] Completar Data safety
- [ ] Completar App content
- [ ] Completar clasificacion por edades
- [ ] Subir capturas y ficha de tienda

## Variables para release

- [ ] `SUPABASE_URL`
- [ ] `SUPABASE_ANON_KEY`
- [ ] `SUPPORT_EMAIL`
- [ ] `PRIVACY_POLICY_URL`
- [ ] `ACCOUNT_DELETION_URL`
