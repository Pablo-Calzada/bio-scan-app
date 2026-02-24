1. Descripción del Proyecto

BIO-SCAN APP es la aplicación cliente del sistema BIO-SCAN.
Está desarrollada en Flutter, permitiendo despliegue multiplataforma:

Android

iOS

Web

Desktop (Windows, macOS, Linux)

La aplicación consume una API REST (backend Laravel) para la gestión de usuarios, animales y funcionalidades relacionadas con el sistema.

2. Tecnologías Utilizadas

Flutter

Dart

Arquitectura por features

Consumo de API REST

Manejo de rutas personalizadas

Gestión de estado (según implementación actual)

3. Requisitos Previos

Antes de ejecutar el proyecto, debes tener instalado:

Flutter SDK (versión estable recomendada)

Dart (incluido con Flutter)

Android Studio o VS Code

Emulador Android o dispositivo físico

(Opcional) Chrome para versión web

Verifica tu instalación con:

flutter doctor

⚠️ Si flutter doctor muestra errores, debes resolverlos antes de continuar.

4. Clonar el Proyecto
git clone <URL_DEL_REPOSITORIO>
cd bio-scan-app
5. Instalación de Dependencias

Dentro del proyecto ejecutar:

flutter pub get

Esto descargará todas las dependencias definidas en pubspec.yaml.

6. Configuración del Entorno
⚠️ DATOS QUE DEBES SOLICITAR A TU SUPERIOR

Para que la app funcione correctamente necesitas:

URL base del backend (API)

Puerto del backend (si no es estándar)

Entorno actual:

Desarrollo

Staging

Producción

Token o sistema de autenticación si es necesario

Si la API requiere HTTPS obligatorio

Ejemplo típico que debes pedir:

BASE_URL=https://api.bioscan.com

No inventes URLs ni uses endpoints antiguos sin confirmación.

7. Configurar la URL del Backend

Busca en el proyecto:

lib/data/api/

O en archivos como:

api_service.dart
config.dart
environment.dart

Y configura correctamente la baseUrl según el entorno.

⚠️ Nunca subas al repositorio una URL de producción modificada sin autorización.

8. Ejecutar el Proyecto
Ejecutar en emulador Android
flutter run
Ejecutar en Chrome (Web)
flutter run -d chrome
Ver dispositivos disponibles
flutter devices
9. Estructura del Proyecto
lib/
 ├── core/
 │    ├── routes.dart
 │    ├── theme/
 ├── data/
 │    ├── api/
 │    ├── models/
 ├── features/
 │    ├── auth/
 │    ├── home/
 │    ├── animals/
 └── main.dart
Descripción:

core/ → Configuración global (rutas, tema, utilidades)

data/ → Acceso a API, modelos y lógica de red

features/ → Organización por módulos funcionales

main.dart → Punto de entrada de la aplicación

10. Buenas Prácticas para Juniors

Antes de hacer cambios:

No modificar rutas sin revisar routes.dart

No cambiar modelos sin revisar el backend

No hardcodear URLs

No subir credenciales al repositorio

No hacer push directo a main

Siempre crear una rama nueva:

git checkout -b feature/nombre-funcionalidad
11. Análisis de Código

Antes de subir cambios ejecutar:

flutter analyze

Corregir errores críticos antes de hacer commit.

12. Limpieza del Proyecto

Si algo falla o hay problemas con dependencias:

flutter clean
flutter pub get
13. Build de Producción
Android (APK)
flutter build apk --release
Web
flutter build web