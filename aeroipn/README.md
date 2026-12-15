\# AEROIPN – Sistema de Reservaciones de Vuelos



\## 1. Información general



\- \*\*Institución:\*\* Instituto Politécnico Nacional

\- \*\*Escuela:\*\* Escuela Superior de Cómputo (ESCOM)

\- \*\*Carrera:\*\* Ingeniería en Sistemas Computacionales

\- \*\*Unidad de aprendizaje:\*\* Bases de Datos

\- \*\*Grupo:\*\* 3CV4

\- \*\*Profesora:\*\* María de Lourdes Salinas Callejas



\### Integrantes



\- Campos Ramírez Daniela

\- Medina Ángeles Carlos Antonio

\- Rivera Martínez Carlos



\## 2. Descripción del proyecto



AEROIPN es un sistema web de reservaciones de vuelos desarrollado como proyecto académico para la unidad de aprendizaje de Bases de Datos.



El sistema permite consultar vuelos, conocer su disponibilidad, aplicar filtros de búsqueda y registrar reservaciones mediante una interfaz web conectada a una base de datos relacional en PostgreSQL.



El proyecto integra el modelado conceptual, lógico y relacional de una base de datos con una aplicación web funcional, utilizando contenedores Docker y servicios de alojamiento en la nube.



\## 3. Enlaces del proyecto



\- \*\*Aplicación pública:\*\* https://aeroipn.onrender.com

\- \*\*Repositorio del equipo:\*\* https://github.com/carlosmedina12/MedinaAngelesCarlosAntonio3CV4\_ISC



\## 4. Problemática



La administración de reservaciones de vuelos requiere organizar información relacionada con pasajeros, aeropuertos, aeronaves, aerolíneas, vuelos y pagos.



Un manejo inadecuado de esta información puede generar duplicidad de reservaciones, inconsistencias en los registros y problemas relacionados con la disponibilidad de lugares.



AEROIPN propone una solución académica mediante una base de datos relacional que permite centralizar la información y establecer restricciones para mantener su integridad.



\## 5. Objetivo general



Diseñar e implementar un sistema web de reservaciones de vuelos respaldado por una base de datos relacional, aplicando conceptos de modelado, integridad referencial, especialización, consultas SQL y reglas de negocio.



\### Objetivos específicos



\- Diseñar los modelos ER, EER y relacional.

\- Implementar el esquema de base de datos en PostgreSQL.

\- Establecer restricciones de integridad y reglas de negocio.

\- Desarrollar una interfaz web para consultar vuelos y registrar reservaciones.

\- Controlar automáticamente la disponibilidad de lugares.

\- Utilizar Docker para facilitar la ejecución del sistema.

\- Implementar una base de datos en la nube mediante Neon.

\- Publicar la aplicación web mediante Render.



\## 6. Funcionalidades



\- Consulta de vuelos registrados en la base de datos.

\- Búsqueda por aeropuerto de origen y destino.

\- Filtrado por fecha y tipo de vuelo.

\- Visualización de horarios, aerolíneas y aeronaves.

\- Consulta de lugares disponibles.

\- Registro de pasajeros y reservaciones.

\- Prevención de reservaciones activas duplicadas.

\- Actualización automática de disponibilidad.

\- Acceso desde diferentes dispositivos mediante internet.



\## 7. Tecnologías utilizadas



| Tecnología | Aplicación |

|---|---|

| HTML5 | Estructura de la interfaz web |

| CSS3 | Diseño visual y adaptación a dispositivos |

| JavaScript | Interacción con el usuario y consumo de la API |

| PHP 8.2 | Procesamiento de solicitudes y conexión con PostgreSQL |

| Apache | Servidor web |

| PostgreSQL | Sistema gestor de bases de datos |

| Docker | Contenedorización de servicios |

| Docker Compose | Administración del entorno local |

| Neon | Alojamiento de PostgreSQL en la nube |

| Render | Despliegue público de la aplicación |

| Git y GitHub | Control de versiones y colaboración |



\## 8. Arquitectura del sistema



El sistema utiliza una arquitectura cliente-servidor organizada en tres capas:



\### Capa de presentación



Interfaz desarrollada con HTML, CSS y JavaScript. Permite consultar vuelos, aplicar filtros y registrar reservaciones.



\### Capa de aplicación



Backend desarrollado en PHP, ejecutado mediante Apache dentro de un contenedor Docker. Procesa las solicitudes del frontend, valida la información y ejecuta operaciones sobre la base de datos.



\### Capa de datos



Base de datos PostgreSQL encargada de almacenar la información del sistema, aplicar restricciones de integridad y controlar la disponibilidad de vuelos.



En la versión pública, el backend se encuentra alojado en Render y se comunica con PostgreSQL mediante Neon utilizando una conexión cifrada.



```mermaid

flowchart TD

&#x20;   A\[Usuario: computadora o celular] -->|HTTPS| B\[Render]

&#x20;   B --> C\[Contenedor Docker]

&#x20;   C --> D\[Apache y PHP]

&#x20;   D -->|Conexion PostgreSQL con TLS| E\[Neon]

&#x20;   E --> F\[(Base de datos AEROIPN)]

```



\## 9. Modelado de la base de datos



\### 9.1 Modelo Entidad-Relación (ER)



El modelo conceptual representa las entidades principales del sistema, sus atributos, relaciones y cardinalidades.



!\[Modelo ER](docs/diagramas/modelo-er.png)



\### 9.2 Modelo Entidad-Relación Extendido (EER)



El modelo extendido incorpora una especialización de la entidad VUELO en tres subtipos:



\- Vuelo nacional.

\- Vuelo internacional.

\- Vuelo chárter.



La especialización es total y disjunta. Cada vuelo debe pertenecer exactamente a uno de los tres subtipos definidos por el sistema.



!\[Modelo EER](docs/diagramas/modelo-eer.png)



\### 9.3 Modelo relacional



El modelo relacional transforma las entidades y relaciones en tablas, utilizando claves primarias y foráneas para garantizar la integridad referencial.



!\[Modelo relacional](docs/diagramas/modelo-relacional.png)



\## 10. Estructura de la base de datos



La implementación contempla diez tablas:



| Tabla | Descripción |

|---|---|

| pasajero | Información de los pasajeros |

| aeropuerto | Información de los aeropuertos |

| aerolinea | Información de las aerolíneas |

| aeronave | Información de las aeronaves |

| vuelo | Información general de los vuelos |

| reservacion | Reservaciones realizadas por los pasajeros |

| pago | Información asociada a los pagos |

| vuelo\_nacional | Atributos específicos de vuelos nacionales |

| vuelo\_internacional | Atributos específicos de vuelos internacionales |

| vuelo\_charter | Atributos específicos de vuelos chárter |



\## 11. Relaciones principales



| Entidades | Cardinalidad |

|---|---|

| Pasajero – Reservación | 1:N |

| Vuelo – Reservación | 1:N |

| Aerolínea – Vuelo | 1:N |

| Aeronave – Vuelo | 1:N |

| Aeropuerto – Vuelo (origen) | 1:N |

| Aeropuerto – Vuelo (destino) | 1:N |

| Reservación – Pago | 1:0..1 |



\## 12. Reglas de negocio e integridad



La base de datos incorpora claves primarias, claves foráneas, restricciones UNIQUE, restricciones CHECK, funciones y triggers.



Entre las reglas implementadas se encuentran:



\- Cada reservación pertenece a un pasajero y a un vuelo.

\- El aeropuerto de origen debe ser diferente al aeropuerto de destino.

\- La capacidad de un vuelo debe ser mayor que cero.

\- Cada vuelo debe pertenecer exactamente a un subtipo.

\- No se permiten reservaciones activas que excedan la capacidad del vuelo.

\- Las reservaciones canceladas no ocupan lugares disponibles.

\- Se previene la duplicidad de reservaciones activas para un mismo pasajero y vuelo.

\- Cada reservación puede tener como máximo un pago asociado.



\### Control de disponibilidad



La vista `disponibilidad\_vuelos` permite consultar la capacidad, los lugares reservados y los lugares disponibles de cada vuelo.



Para vuelos programados:



Lugares disponibles = Capacidad − Reservaciones activas



Las reservaciones pendientes y confirmadas se consideran activas.



El trigger `controlar\_disponibilidad` valida las operaciones de reservación para impedir que se exceda la capacidad disponible.



\## 13. Estructura del proyecto



```text

aeroipn/

├── api/

│   ├── conexion.php

│   ├── reservas.php

│   └── vuelos.php

├── db/

│   ├── init.sql

│   ├── restricciones.sql

│   ├── disponibilidad.sql

│   └── datos.sql

├── docs/

│   ├── diagramas/

│   └── evidencias/

├── .dockerignore

├── .env.example

├── .gitignore

├── compose.yaml

├── Dockerfile

├── index.html

├── script.js

├── styles.css

└── README.md

```



\## 14. Scripts de base de datos



| Archivo | Función |

|---|---|

| db/init.sql | Creación de tablas y restricciones estructurales |

| db/restricciones.sql | Validación de la especialización de vuelos |

| db/disponibilidad.sql | Vista y reglas de disponibilidad |

| db/datos.sql | Inserción de datos de demostración |



Los scripts se encuentran configurados para ejecutarse en orden durante la inicialización de un volumen nuevo de PostgreSQL.



\## 15. Instalación y ejecución local



\### Requisitos



\- Git.

\- Docker Desktop.

\- Docker Compose.

\- Navegador web.



\### Clonar el repositorio



```bash

git clone https://github.com/carlosmedina12/MedinaAngelesCarlosAntonio3CV4\_ISC.git

cd MedinaAngelesCarlosAntonio3CV4\_ISC/aeroipn

```



El código actualizado debe estar disponible en la rama seleccionada.



\### Configurar las variables de entorno



En Windows:



```cmd

copy .env.example .env

```



En Linux o macOS:



```bash

cp .env.example .env

```



Editar el archivo `.env` y establecer una contraseña local:



```env

DB\_HOST=db

DB\_PORT=5432

DB\_NAME=aeroipn

DB\_USER=aeroipn\_user

DB\_PASSWORD=TU\_CONTRASENA\_LOCAL

DB\_SSLMODE=disable



LOCAL\_DB\_PASSWORD=TU\_CONTRASENA\_LOCAL

```



Las variables DB\_PASSWORD y LOCAL\_DB\_PASSWORD deben contener la misma contraseña cuando se utiliza la base de datos local.



\### Levantar los servicios



```bash

docker compose up --build -d

```



\### Verificar los contenedores



```bash

docker compose ps

```



\### Acceder a la aplicación



http://localhost:8080



\### Consultar la base de datos



```bash

docker compose exec db psql -U aeroipn\_user -d aeroipn

```



Mostrar las tablas:



```sql

\\dt

```



Consultar la disponibilidad:



```sql

SELECT \* FROM disponibilidad\_vuelos;

```



Salir de PostgreSQL:



```sql

\\q

```



\### Detener los servicios



```bash

docker compose down

```



Los datos se conservan mediante el volumen persistente de Docker.



\## 16. API del sistema



| Método | Endpoint | Función |

|---|---|---|

| GET | /api/vuelos.php | Consultar vuelos disponibles |

| POST | /api/reservas.php | Registrar una reservación |



La comunicación entre el frontend y el backend se realiza mediante solicitudes HTTP y respuestas en formato JSON.



\## 17. Despliegue en la nube



La aplicación se encuentra publicada mediante Render, utilizando el Dockerfile del proyecto.



La base de datos se encuentra alojada en Neon, lo que permite consultar y registrar información sin depender de que la computadora local permanezca encendida.



La conexión utiliza variables de entorno privadas y validación TLS mediante el modo `verify-full`.



Para la aplicación se utiliza un usuario de PostgreSQL con permisos limitados a las operaciones necesarias.



Las credenciales no se almacenan en el repositorio.



\## 18. Pruebas de funcionamiento



Se realizaron pruebas para comprobar:



\- Creación de tablas y relaciones.

\- Integridad referencial.

\- Especialización total y disjunta.

\- Control de capacidad de vuelos.

\- Prevención de reservaciones duplicadas.

\- Consulta de vuelos desde la aplicación.

\- Registro de reservaciones desde un dispositivo móvil.

\- Persistencia de información en Neon.

\- Actualización de lugares disponibles.



\### Consulta de reservaciones registradas



```sql

SELECT

&#x20;   r.id\_reservacion,

&#x20;   p.nombre,

&#x20;   p.correo,

&#x20;   v.numero\_vuelo,

&#x20;   r.estado,

&#x20;   r.fecha\_reservacion

FROM reservacion r

JOIN pasajero p

&#x20;   ON r.id\_pasajero = p.id\_pasajero

JOIN vuelo v

&#x20;   ON r.id\_vuelo = v.id\_vuelo

ORDER BY r.id\_reservacion DESC;

```



\### Consulta de disponibilidad



```sql

SELECT

&#x20;   numero\_vuelo,

&#x20;   capacidad,

&#x20;   lugares\_reservados,

&#x20;   lugares\_disponibles

FROM disponibilidad\_vuelos

WHERE numero\_vuelo = 'AM101';

```



Durante la prueba final se obtuvieron los siguientes resultados:



| Vuelo | Capacidad | Reservados | Disponibles |

|---|---:|---:|---:|

| AM101 | 160 | 5 | 155 |



\## 19. Evidencias



\### Despliegue en Render



!\[Despliegue](docs/evidencias/despliegue-render.png)



\### Aplicación pública



!\[Aplicación pública](docs/evidencias/pagina-publica.png)



\### Reservación desde un dispositivo móvil



!\[Reservación](docs/evidencias/reservacion-celular.png)



\### Registro de la reservación en Neon



!\[Registro en PostgreSQL](docs/evidencias/registro-neon.png)



\### Actualización de disponibilidad



!\[Disponibilidad](docs/evidencias/disponibilidad-neon.png)

### Prueba de instalación independiente

Se realizó una prueba de reproducibilidad utilizando contenedores Docker independientes y un volumen nuevo de PostgreSQL, sin modificar la base de datos original ni los servicios desplegados en la nube.

Los cuatro scripts SQL se ejecutaron correctamente durante la inicialización de PostgreSQL 16.

Se verificó la creación de diez tablas, cinco triggers, dos funciones, una vista y seis vuelos de demostración.

La aplicación web se ejecutó temporalmente en el puerto 8081, conectada exclusivamente a la base de datos local de prueba.

Se registró exitosamente una reservación con identificador 4 para el vuelo AM101.

| Concepto | Antes de reservar | Después de reservar |
|---|---:|---:|
| Capacidad | 160 | 160 |
| Lugares reservados | 2 | 3 |
| Lugares disponibles | 158 | 157 |

#### Inicialización de la base de datos

![Tablas de instalación local](docs/evidencias/instalacion-local-tablas.png)

#### Registro de reservación local

![Reservación local](docs/evidencias/instalacion-local-reservacion.png)

#### Verificación de los datos

![Verificación local](docs/evidencias/instalacion-local-verificacion.png)

Los resultados demuestran que los componentes del sistema pueden ejecutarse de manera independiente de los servicios en la nube. La prueba se realizó mediante comandos Docker individuales.

\## 20. Alcance y limitaciones



AEROIPN es un proyecto académico de demostración y no representa un servicio comercial de transporte aéreo.



\- Los vuelos y las reservaciones son simulados.

\- Se utilizan datos ficticios.

\- No se realizan cobros reales.

\- El registro de pagos forma parte del modelo de datos, pero no existe una pasarela de pago integrada.

\- No se incluye una interfaz de administración o cancelación de reservaciones.

\- El servicio gratuito de Render puede presentar un tiempo de espera al iniciar después de un periodo de inactividad.

\- Los datos de demostración requieren actualizarse cuando las fechas de los vuelos dejan de estar vigentes.



\## 21. Conclusión



El desarrollo de AEROIPN permitió aplicar los conocimientos adquiridos en la unidad de aprendizaje de Bases de Datos, desde el diseño conceptual hasta la implementación de una aplicación web conectada a PostgreSQL.



La integración de restricciones, funciones, triggers y vistas permitió establecer mecanismos para mantener la consistencia de los datos y controlar la disponibilidad de vuelos.



Asimismo, el uso de Docker, Neon y Render permitió implementar una solución accesible desde diferentes dispositivos, demostrando la integración de una base de datos relacional con tecnologías de desarrollo y despliegue web.