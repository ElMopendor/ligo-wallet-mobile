<p align="center">
  <img src="assets/images/logo_complete.svg" width="120"/>
</p>

<h1 align="center">Ligo Wallet Mobile</h1>

<p align="center">
Flutter • Clean Architecture • BLoC • Dio • GoRouter
</p>

# Ligo Wallet Mobile

Aplicación móvil desarrollada en Flutter para la gestión de cuentas, movimientos y transferencias de dinero.

## Tabla de contenidos

- Recursos adicionales
- Requisitos previos
- Configuración del proyecto
- Variables de entorno
- Arquitectura
- Flujo de una solicitud
- Inyección de dependencias
- Gestión de estado
- Organización del proyecto
- Capturas de pantalla
- Documentación del código
- Cumplimiento de requerimientos
- Tecnologías utilizadas
- Decisiones técnicas

--

## Recursos adicionales

Con el objetivo de facilitar la revisión de la prueba técnica, se incluyen los siguientes recursos:

- **Declaración de uso de Inteligencia Artificial:** [`AI-DECLARATION-USE.md`](AI-DECLARATION-USE.md)
- **Capturas de pantalla y video demostrativo:**  
  https://drive.google.com/drive/folders/1uXhE7mwqa8XhXf5MKE6OwMIReCxllZke?usp=sharing

--

## Requisitos previos

Antes de ejecutar el proyecto asegúrese de contar con las siguientes herramientas instaladas:

| Herramienta    | Versión            |
| -------------- | ------------------ |
| Flutter        | 3.41.1             |
| Dart           | 3.11.0             |
| Android Studio | Última versión     |
| Xcode          | (Solo macOS / iOS) |
| Git            | Última versión     |

Verifique la instalación ejecutando:

```bash
flutter doctor
```

---

## Configuración del proyecto

### 1. Clonar el repositorio

```bash
git clone <repository-url>
cd ligo_wallet_app
```

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Definir la URL del backend

La aplicación utiliza `--dart-define` para configurar la URL base del backend.

Ejemplo:

```bash
--dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Si ejecuta la aplicación desde un dispositivo físico, reemplace `localhost` por la dirección IP de la máquina donde se encuentre ejecutando el backend.

Por ejemplo:

```bash
--dart-define=API_BASE_URL=http://192.168.1.172:3000
```

### 4. Ejecutar la aplicación

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:3000
```

O especificando un dispositivo:

```bash
flutter devices

flutter run \
  -d <device-id> \
  --dart-define=API_BASE_URL=http://192.168.1.172:3000
```

---

## Ejecutar pruebas

### Unit Testing

```bash
flutter test
```

### Ejecutar un archivo específico

```bash
flutter test test/features/auth/presentation/bloc/login_bloc_test.dart
```

---

## Análisis estático

```bash
flutter analyze
```

---

## Funcionalidades

- Autenticación mediante JWT.
- Registro de usuarios.
- Consulta de saldo disponible.
- Historial de movimientos.
- Detalle de movimientos.
- Transferencias entre usuarios.
- Recepción de dinero mediante código QR.
- Consulta de contactos del dispositivo.
- Detección automática de pérdida de conexión.
- Gestión automática de sesión.

---

## Arquitectura

La aplicación fue desarrollada siguiendo los principios de **Clean Architecture**, organizando el código en capas independientes para favorecer la mantenibilidad, escalabilidad, reutilización y facilidad de pruebas.

```
Presentation
      │
      ▼
Application
      │
      ▼
Domain
      │
      ▼
Repository
      │
      ▼
Datasource
```

---

### Presentation

Contiene toda la interacción con el usuario y el estado de la interfaz.

Responsabilidades:

- Pages
- Widgets reutilizables
- Bloc / Cubit
- Navegación
- Estados de UI

La presentación nunca accede directamente a fuentes de datos, sino que interactúa únicamente con la capa de **Application**.

---

### Application

Orquesta los casos de uso de la aplicación.

Responsabilidades:

- Use Cases
- Coordinación entre Presentation y Domain
- Ejecución de reglas de negocio

Cada caso de uso representa una única acción del sistema, por ejemplo:

- Login
- Obtener movimientos
- Transferir dinero
- Obtener saldo
- Buscar usuario por teléfono

---

### Domain

Representa el núcleo del negocio y es completamente independiente de Flutter y de cualquier implementación de infraestructura.

Contiene:

- Entities
- Contratos de negocio
- Reglas del dominio

Las entidades representan el modelo del negocio y son utilizadas por todas las capas superiores.

---

### Repository

Define el contrato entre el dominio y las fuentes de datos.

Cada repositorio abstrae el origen de la información, permitiendo cambiar la implementación sin afectar la lógica de negocio.

Ejemplos:

- AuthRepository
- MovementsRepository
- AccountsRepository
- UsersRepository

---

### Datasource

Es la única capa responsable de comunicarse con recursos externos.

Incluye:

- Remote Data Sources (REST API)
- Local Data Sources (Secure Storage, Contactos)

Esta separación permite reemplazar fácilmente una fuente de datos por otra sin modificar las capas superiores.

---

## Flujo de una solicitud

```
UI
 ↓
Bloc / Cubit
 ↓
UseCase
 ↓
Repository
 ↓
Datasource
 ↓
REST API / Local Storage
```

Cada capa conoce únicamente la inmediatamente inferior, reduciendo el acoplamiento y facilitando el mantenimiento del proyecto.

## Inyección de dependencias

Se utiliza **GetIt** como contenedor de dependencias para registrar:

- Repositories
- UseCases
- DataSources
- Bloc / Cubit
- Servicios compartidos

Toda la configuración se centraliza en `injection_container.dart`.

---

## Gestión de estado

La aplicación utiliza **flutter_bloc**.

Se emplean:

- Bloc para flujos complejos.
- Cubit para estados simples o de una única responsabilidad.

Cada feature administra su propio estado de forma independiente.

---

## Organización del proyecto

```
lib
├── core
│   ├── di
│   ├── network
│   ├── router
│   ├── storage
│   ├── theme
│   ├── usecase
│   └── widgets
│
├── features
│   ├── auth
│   └── movements
│
└── main.dart
```

Cada feature mantiene la siguiente estructura:

```
feature
├── data
│   ├── datasources
│   ├── models
│   └── repositories
│
├── domain
│   ├── entities
│   ├── repositories
│   └── usecases
│
└── presentation
    ├── bloc
    ├── pages
    └── widgets
```

---

## Documentación del código

El proyecto incluye documentación en el código mediante comentarios de documentación de Dart (`///`).

Para generar la documentación de la API localmente:

```bash
dart doc
```

Una vez generada, abra el siguiente archivo en su navegador:

```text
doc/api/index.html
```

La documentación generada incluye:

- Repositorios del dominio.
- Data Sources.
- Casos de uso.
- Clases públicas.
- Contratos de la API.

---

## Cumplimiento de requerimientos

### Arquitectura y buenas prácticas

- [x] Flutter 3 con Null Safety
- [x] Clean Architecture
- [x] Repository Pattern
- [x] Gestión de estado con flutter_bloc (Bloc / Cubit)
- [x] Inyección de dependencias mediante GetIt
- [x] Manejo centralizado de errores
- [x] Aplicación de principios SOLID
- [x] Código desacoplado y reutilizable
- [x] Navegación centralizada con GoRouter
- [x] Organización del proyecto por Features

---

### Calidad del código

- [x] Separación de responsabilidades por capas
- [x] Casos de uso independientes
- [x] Repositorios desacoplados del origen de datos
- [x] Data Sources remotos y locales
- [x] Modelos independientes de las entidades de dominio
- [x] Uso de Entities en la capa Domain
- [x] Uso de Equatable para comparación de estados y entidades

---

### Funcionalidades implementadas

- [x] Inicio de sesión
- [x] Registro de usuarios
- [x] Gestión de sesión
- [x] Consulta de saldo
- [x] Consulta de movimientos
- [x] Detalle de movimiento
- [x] Transferencias entre usuarios
- [x] Recepción de dinero mediante código QR
- [x] Actualización de información mediante Pull to Refresh
- [x] Búsqueda de usuarios por número telefónico
- [x] Detección de pérdida de conexión a Internet
- [x] Cierre automático de sesión al salir de la aplicación

---

### Testing

- [x] Unit Testing de Data Sources
- [x] Unit Testing de Repository Implementations
- [x] Unit Testing de Use Cases
- [x] Unit Testing de Bloc / Cubit

---

### Tecnologías utilizadas

- [x] Flutter
- [x] Dart
- [x] flutter_bloc
- [x] Dio
- [x] GoRouter
- [x] GetIt
- [x] Equatable
- [x] Dartz
- [x] Flutter Secure Storage
- [x] Mocktail
- [x] bloc_test
- [x] flutter_test

## Decisiones técnicas

Durante el desarrollo se priorizó:

- Bajo acoplamiento entre capas.
- Escalabilidad mediante arquitectura Feature First.
- Independencia entre la lógica de negocio y la interfaz de usuario.
- Facilidad para realizar pruebas unitarias.
- Centralización de la gestión de dependencias.
- Centralización del manejo de errores.
- Reutilización de componentes y widgets.

```

```
