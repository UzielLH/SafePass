# SafePass — Mobile App (Flutter)

App móvil del kit de diseño **SafePass**: recogidas seguras de niños en la
escuela, con roles separados para **Padre/Madre** y **Maestro/a**, codigos QR
con vencimiento, contactos de confianza, historial, panel de emergencia y
control de salidas.

Esta carpeta es el **front-end** de SafePass en Flutter. No incluye backend.
Toda la capa de datos está aislada en `lib/services/` y por defecto opera con
**mock data** local, para que puedas correr la app sin ningún servidor.

## Pantallas implementadas (1–21 del spec)

- **Auth/Onboarding (01–03):** Splash, Login (con rol), Registro de padre.
- **Padre (04–15, 21):** Home, lista de hijos, detalle de hijo, generación de QR
  en 2 pasos, visualización del QR con cuenta regresiva (estado activo /
  expirado), compartir QR vía WhatsApp/SMS/enlace, contactos de confianza,
  formulario alta/edición/borrado de contacto, historial con filtros y bottom
  sheet de detalle, panel de emergencia inverso (911, contactos), ubicación del
  hijo (mapa placeholder + zona segura), perfil con sección "Mis hijos",
  seguridad y notificaciones.
- **Maestro (16–20):** Home con stats por grupo, escáner QR (cámara real con
  `mobile_scanner` + botones de simulación), pantalla de validación válido,
  pantalla de inválido/expirado con shake animation, control de salidas del
  día con barra de progreso y filtros.

Todas las pantallas son `375×812` (iPhone 14), siguen la paleta de marca al
pie de la letra y respetan los tokens de tipografía Inter (h1..h4 / body /
label / button / mono).

## Estructura del proyecto

```
lib/
├── core/
│   ├── config/env.dart            # API_BASE_URL, USE_MOCK_DATA
│   ├── theme/                     # AppColors, AppTextStyles, AppDimens, AppTheme
│   └── utils/                     # Validators, Formatters
├── models/                        # AppUser, Child, TrustedContact, PickupQr, PickupEvent...
├── services/                      # Capa de datos (mock → API)
│   ├── api_client.dart            # Dio + interceptores + manejo de errores
│   ├── api_exception.dart         # Dominio de errores
│   ├── auth_service.dart
│   ├── children_service.dart
│   ├── contacts_service.dart
│   ├── pickups_service.dart
│   ├── qr_service.dart
│   ├── teacher_service.dart
│   ├── token_storage.dart         # flutter_secure_storage
│   └── mock_data.dart             # Datos para demo / desarrollo
├── state/                         # Providers (auth, children, contacts)
├── router/app_router.dart         # go_router con guards por rol
├── screens/
│   ├── auth/                      # Splash, Login, Register
│   ├── parent/                    # 12 pantallas del padre
│   └── teacher/                   # 4 pantallas del maestro
├── widgets/                       # Componentes reutilizables (SPAvatar, StatusPill,
│                                  #   ContactCard, ChildCard, MetricCard, PrimaryButton,
│                                  #   SPTextField, SPCard, SPLoader/Empty/Error,
│                                  #   SPTopBar, SectionHeader, ParentBottomNav,
│                                  #   ScannerOverlay, ActionQuickCard, TimelineItem)
└── main.dart
```

## Ejecutar la app

Requisitos: Flutter 3.41+, Dart 3.11+.

```bash
cd app3
flutter pub get
flutter run -d <device>
```

Modo demo (mock data, sin backend): es el default.

```bash
flutter run --dart-define=USE_MOCK_DATA=true
```

## Conectar el backend real

Cuando tu API esté lista:

```bash
flutter run \
  --dart-define=API_BASE_URL=https://tu-api.com/v1 \
  --dart-define=USE_MOCK_DATA=false
```

Endpoints esperados (puedes alinearlos en cada servicio):

```
POST /auth/login           { email, password, role }   → { accessToken, refreshToken, user }
POST /auth/register        { fullName, email, phone, password, role }  → { accessToken, user }
POST /auth/forgot          { email }
POST /auth/logout
GET  /children
GET  /children/:id
GET  /children/:id/pickups
GET  /contacts?q=
POST /contacts             body: TrustedContact JSON
PUT  /contacts/:id
DELETE /contacts/:id
POST /qr/generate          { childId, pickupPersonName, ..., expiresAt }
POST /qr/validate          { payload }
POST /qr/:code/confirm     { teacherId }
GET  /pickups?filter=
GET  /teacher/groups/:group/students
```

Todos los servicios usan `Dio` con un interceptor que inyecta el `Bearer`
token desde `flutter_secure_storage` y traduce los errores HTTP a
`ApiException`/`NetworkException`/`UnauthorizedException`/`ValidationException`.
La UI **solo** muestra mensajes genéricos al usuario y nunca expone trazas
internas.

## Permisos del sistema

Ya configurados:

- **Android** (`android/app/src/main/AndroidManifest.xml`): `CAMERA`,
  `INTERNET`, `ACCESS_FINE_LOCATION`, `CALL_PHONE`, `READ_MEDIA_IMAGES`.
  También quedó declarado `<queries>` para `tel`, `sms`, `whatsapp` y `https`.
- **iOS** (`ios/Runner/Info.plist`): `NSCameraUsageDescription`,
  `NSPhotoLibraryUsageDescription`,  `NSLocationWhenInUseUsageDescription`,
  `LSApplicationQueriesSchemes`.

## Validaciones

`lib/core/utils/validators.dart` cubre todos los inputs (email, contraseña con
mínimo de 8 chars + letra + número, confirmación, nombre completo, teléfono
con 10+ dígitos, etc.). Todos los `Form` validan con
`AutovalidateMode.onUserInteraction` (mensajes aparecen en cuanto el usuario
escribe). Los botones de envío se bloquean mientras hay request en curso y
muestran spinner.

## Manejo de errores en UI

- Pantallas con datos remotos exponen `SPLoader`, `SPEmptyState` o
  `SPErrorState` según el estado.
- Errores HTTP/red caen en `SnackBar` con texto claro en español.
- Acciones críticas (eliminar contacto, cerrar sesión) muestran diálogo de
  confirmación.

## Accesibilidad

- Tipografía Inter con tamaños de 12 a 28pt.
- Touch targets ≥44pt (botones grandes 56pt, botones medianos 48pt).
- Contraste AA: text-dark sobre white = 13.6:1, primary-dark sobre white = 7.5:1.
- Estados nunca dependen sólo del color (siempre acompañados de ícono o texto).
- Todos los `IconButton` tienen `tooltip` y los `Image.network` tienen
  fallback a iniciales/emoji.

## Tests

Se incluyen tests unitarios para los validators críticos (`test/widget_test.dart`).

```bash
flutter test
```

## Próximos pasos (a definir con backend)

- Implementar firma y verificación del payload QR del lado del servidor.
- Subida real de fotos de perfil (S3 / presigned URL).
- Notificaciones push (`firebase_messaging`) para los toggles ya cableados en
  el perfil del padre.
- Geolocalización real del hijo (Google Maps + Geofencing).

---

App desarrollada como portado pixel-perfect del kit de diseño SafePass
(definido en `mobil_II/P3/safepass`).
