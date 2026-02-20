# 🐾 Nutricione BIO-SCAN - App Móvil (Frontend)

Bienvenido al repositorio oficial del frontend de **Nutricione BIO-SCAN**, una aplicación móvil desarrollada en **Flutter** diseñada para la gestión clínica y nutricional de mascotas (perros, gatos y hurones), incluyendo el cálculo avanzado de dietas BARF.

Este proyecto actúa como el cliente móvil que consume la [API Backend en PHP](https://github.com/Pablo-Calzada/BIO-SCAN-PHP-).

---

## 🛠️ Tecnologías Utilizadas

* **Framework:** Flutter (Dart)
* **Gestión de Estado:** `ValueNotifier` (Estado global ligero nativo)
* **Peticiones HTTP:** Paquete `http` para consumo de API REST
* **Generación de PDFs:** Paquetes `pdf` y `printing` para reportes nutricionales
* **Diseño:** UI/UX corporativa en Modo Oscuro (Dorado y Negro)

---

## 📋 Requisitos Previos

Para compilar y ejecutar esta aplicación en un entorno local, el evaluador necesitará:

1. **Flutter SDK** instalado y configurado en el PATH (versión 3.0 o superior).
2. **Android Studio** (con el plugin de Flutter/Dart y un Emulador configurado) o un dispositivo físico Android/iOS.
3. **Visual Studio Code** (Recomendado) con las extensiones de Flutter.
4. **El Backend de PHP ejecutándose en local** (Ver el repositorio de la API para instrucciones de XAMPP/PostgreSQL).

---

## 🚀 Guía de Instalación y Ejecución

Sigue estos pasos para arrancar la aplicación en tu entorno de desarrollo:

### 1. Clonar el repositorio
Abre tu terminal y clona este proyecto en tu carpeta de desarrollo:
git clone [https://github.com/Pablo-Calzada/bio-scan-app.git]
cd bio-scan-app

### 2. Instalar las dependencias
Descarga todos los paquetes necesarios definidos en el pubspec.yaml:

flutter pub get

### 3. ⚠️ IMPORTANTE: Configurar la conexión con el Backend
Como la aplicación consume una API alojada en un servidor local (XAMPP), el emulador necesita saber la dirección IP de tu ordenador (no sirve usar localhost en el emulador Android).

Abre tu terminal de Windows y escribe ipconfig (o ifconfig en Mac/Linux) para averiguar tu dirección IPv4 local (ej. 192.168.1.X).

En VS Code, abre el archivo lib/api_service.dart.

Busca la variable global de la URL base y sustitúyela por tu IP:

// En lib/api_service.dart
final String baseUrl = "http://TU_DIRECCION_IP/BIO-SCAN"; 
// Ejemplo: "[http://192.168.1.123/BIO-SCAN](http://192.168.1.123/BIO-SCAN)"

### 4. Ejecutar la Aplicación
Arranca tu emulador o conecta tu móvil, y ejecuta el siguiente comando:

flutter run

### 📱 Funcionalidades Principales (EPIC 1 Completada)
La arquitectura de la app está construida poniendo a la mascota en el centro de la experiencia de usuario:

Gestión de Sesión: Login, registro y recuperación de contraseñas.

Mascota Activa (Estado Global): Sistema de navegación donde el usuario selecciona un paciente y toda la interfaz (calculadoras, resúmenes) pivota sobre el pet_id de esa mascota.

CRUD de Mascotas: Creación, edición, listado y eliminación de perfiles de Perros, Gatos y Hurones de forma unificada.

Calculadora Nutricional (Kcal): Estimación rápida de raciones de mantenimiento conectada al peso real de la mascota activa.

Constructor BARF: Interfaz avanzada para buscar ingredientes, asignar gramos y calcular macros (Proteína, Grasa, Fibra, Calcio, Fósforo) para guardar dietas médicas.