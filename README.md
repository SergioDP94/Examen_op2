# Caso 2 · Dashboard de operaciones con Supabase

## Situación

Una empresa de distribución necesita conocer cuántas operaciones registra, cómo se distribuyen entre sus sedes y qué proporción se completa. Construye y publica un dashboard en Python y Streamlit conectado a la base PostgreSQL alojada en Supabase.

Este caso prioriza la conexión, el uso de **Secrets** y la consulta de dos tablas pequeñas. Los datos son material de práctica académica y no contienen información personal real.

## Archivos

| Archivo | Uso |
|---|---|
| [C2_sedes.csv](C2_sedes.csv) | 3 sedes; fuente para la carga del docente |
| [C2_operaciones.csv](C2_operaciones.csv) | 200 operaciones; fuente para la carga del docente |
| [cargar_supabase.py](cargar_supabase.py) | Crea y carga las tablas; puede crear un usuario de lectura |
| [consultas.sql](consultas.sql) | Consultas de lectura para el alumno |
| [requirements.txt](requirements.txt) | Dependencias de la carga y del dashboard |
| [.streamlit/secrets.example.toml](.streamlit/secrets.example.toml) | Plantilla pública sin credenciales reales |
| [.gitignore](.gitignore) | Excluye el archivo privado de secretos |

Los CSV son el respaldo para preparar la base. **La aplicación del examen debe leer desde Supabase**, no desde los CSV.

## Tablas y columnas

Las tablas se llaman exactamente `public."C2_sedes"` y `public."C2_operaciones"`. El prefijo es **C2_**, con C mayúscula. Conserva las comillas dobles en las consultas SQL, porque PostgreSQL convierte a minúsculas los identificadores que se escriben sin comillas.

### C2_sedes

| Columna | Tipo en PostgreSQL | Descripción |
|---|---|---|
| `id_sede` | INTEGER | Identificador único de la sede |
| `nombre_sede` | TEXT | Sede Norte, Sede Centro o Sede Sur |
| `zona` | TEXT | Lima Norte, Lima Centro o Lima Sur |

### C2_operaciones

Cada fila corresponde a una operación de entrega. El periodo de registro comprende del **1 al 30 de noviembre de 2026**.

| Columna | Tipo en PostgreSQL | Descripción |
|---|---|---|
| `id_operacion` | INTEGER | Identificador único de la operación |
| `fecha` | DATE | Fecha de registro de la operación |
| `id_sede` | INTEGER | Sede responsable; se relaciona con `C2_sedes.id_sede` |
| `tipo_servicio` | TEXT | Regular o Urgente |
| `estado` | TEXT | Pendiente, Completada o Cancelada |
| `cantidad_paquetes` | INTEGER | Paquetes incluidos en la operación |
| `tiempo_estimado_horas` | NUMERIC(8,1) | Tiempo previsto para completar la entrega |
| `tiempo_real_horas` | NUMERIC(8,1) | Tiempo que tomó completarla; vacío/NULL si está pendiente o cancelada |

Las operaciones completadas tienen tiempo real. Los valores vacíos de operaciones pendientes o canceladas representan tiempos que no corresponde promediar: no los reemplaces por cero. La fecha sirve para analizar las operaciones según su registro, no según su fecha de finalización.

## Requisitos para el alumno

1. Conectarse a Supabase usando las credenciales facilitadas por el docente y guardadas en **Secrets**.
2. Consultar las tablas y relacionarlas por `id_sede`. Se puede utilizar la consulta principal de `consultas.sql` o leer ambas tablas y unirlas con pandas.
3. Presentar tres indicadores y tres gráficos.
4. Incorporar filtros de rango de fechas y sede.
5. Incluir dos conclusiones operativas.
6. Demostrar que el dashboard refleja una modificación realizada por el docente en la base.

### Indicadores mínimos

| Indicador | Definición |
|---|---|
| Operaciones registradas | Cantidad de operaciones de la selección, incluyendo los tres estados |
| Operaciones completadas (%) | Operaciones completadas / operaciones registradas × 100 |
| Tiempo real promedio (horas) | Promedio del tiempo real únicamente entre las completadas |

El porcentaje de completadas incluye las canceladas en su denominador. El tiempo promedio corresponde al ciclo completo de cada operación completada, aunque su registro pertenezca a una fecha anterior.

### Gráficos mínimos

- Cantidad de operaciones por día de registro.
- Cantidad de operaciones por sede.
- Distribución de operaciones por estado.

Todos los indicadores y gráficos deben responder a los filtros. Como extensión opcional, se puede calcular el porcentaje de entregas a tiempo: tiempo real menor o igual al estimado, únicamente entre las completadas.

## Configuración del alumno: Secrets

Utiliza **Python 3.11 o superior**. Trabaja desde la carpeta del proyecto e instala las dependencias:

```bash
python -m pip install -r requirements.txt
```

Duplica `.streamlit/secrets.example.toml` con el nombre `.streamlit/secrets.toml` y completa sus valores con los datos privados entregados por el docente. Para conexión mediante **Session pooler**, la configuración tendrá esta forma:

```toml
[connections.supabase]
dialect = "postgresql"
driver = "psycopg"
host = "COPIAR_HOST_DEL_SESSION_POOLER"
port = 5432
database = "postgres"
username = "c2_lector.TU_PROJECT_REF"
password = "CONTRASENA_PRIVADA_DEL_LECTOR"
query = { sslmode = "require" }
```

Los valores de ejemplo son marcadores. El host exacto lo proporciona el docente; no se puede deducir de la región. La contraseña es la del usuario de lectura de PostgreSQL, no la contraseña de acceso al sitio web de Supabase. Este caso utiliza una conexión SQL; no requiere una API key de Supabase.

El archivo `.gitignore` excluye `.streamlit/secrets.toml`. **No subas ese archivo a GitHub ni escribas las credenciales en `app.py`.** La plantilla `secrets.example.toml` sí puede permanecer en el repositorio.

Un punto de partida para consultar la información es:

```python
import pandas as pd
import streamlit as st

conexion = st.connection("supabase", type="sql")

consulta = '''
SELECT o.*, s.nombre_sede, s.zona
FROM public."C2_operaciones" AS o
LEFT JOIN public."C2_sedes" AS s
    ON o.id_sede = s.id_sede
'''

df = conexion.query(consulta, ttl=60)
df["fecha"] = pd.to_datetime(df["fecha"])
```

Después se deben filtrar los datos y construir los indicadores y gráficos. `ttl=60` permite reutilizar el resultado durante un máximo de 60 segundos. Tras una actualización del docente, espera a que venza ese plazo y vuelve a ejecutar la aplicación para consultar los datos actualizados. Un rerun anterior al vencimiento puede seguir utilizando el resultado guardado en caché.

### Publicación en Streamlit Community Cloud

1. Sube el código, las dependencias y esta plantilla al repositorio. Mantén el archivo privado `secrets.toml` fuera de GitHub.
2. Crea la aplicación en Community Cloud seleccionando el repositorio y el archivo `app.py`.
3. Pega la configuración TOML con los valores privados en **Secrets**, dentro de las opciones avanzadas de despliegue o de la configuración de la aplicación.
4. Publica y verifica que la lectura de Supabase funcione.

Entrega el enlace al dashboard y al repositorio, con instrucciones breves de ejecución y tus dos conclusiones. En la sustentación explica la conexión y cómo protegiste las credenciales, sin mostrar la contraseña.

## Preparación del docente: carga a Supabase

Esta sección corresponde al docente. El alumno recibe la conexión de lectura y no ejecuta la carga.

### 1. Validar los CSV

Desde esta carpeta, después de instalar las dependencias:

```bash
python cargar_supabase.py --solo-validar
```

Este comando revisa los archivos sin acceder a la base y no necesita credenciales.

### 2. Configurar las credenciales de carga

En tu proyecto de Supabase, abre **Connect** y selecciona **Session pooler**, con puerto **5432**. Copia el host y el nombre de usuario exactos. Utiliza este modo para la carga y el dashboard del examen.

Duplica la plantilla como `.streamlit/secrets.toml`. Para la carga inicial, configura el usuario administrador de la base, normalmente `postgres.TU_PROJECT_REF`, y su contraseña de PostgreSQL. El resto de la estructura TOML es la misma que la indicada antes. Si utilizas conexión directa en lugar de pooler, el usuario normalmente es `postgres`, pero la red debe poder alcanzar ese endpoint.

Guarda esta configuración solo en tu equipo. No la entregues a los alumnos.

### 3. Crear tablas, cargar y preparar el usuario de lectura

```bash
python cargar_supabase.py --crear-lector
```

El script pedirá dos veces una contraseña nueva para `c2_lector`. La entrada no se muestra en la terminal y se requiere un mínimo de 12 caracteres.

El comando:

- Crea únicamente `public."C2_sedes"` y `public."C2_operaciones"`.
- Carga las 3 sedes y las 200 operaciones.
- Define la clave primaria de cada tabla y la relación mediante `id_sede`.
- Habilita RLS y retira permisos de estas tablas a los roles de acceso por API `anon` y `authenticated`, así como a `PUBLIC`.
- Crea `c2_lector`, le concede SELECT sobre las dos tablas y configura sus políticas de lectura.
- Confirma todos los cambios en una transacción; si algo falla, revierte la carga de esa ejecución.

Si alguna tabla `C2_` ya existe, el script se detiene sin sobrescribirla. Con `--crear-lector` también se detiene si ya existe `c2_lector`, sin modificar su contraseña ni sus permisos. No se incluyen comandos de borrado ni de reemplazo de tablas.

Para cargar solo las tablas, sin crear el usuario de lectura, se puede ejecutar `python cargar_supabase.py`. En ese caso el docente debe configurar por su cuenta los permisos y políticas del usuario que facilitará a los alumnos.

### 4. Entregar la conexión de lectura

Comparte de forma privada el host, puerto, nombre de la base, usuario y contraseña del lector. En **Session pooler**, su nombre de conexión es `c2_lector.TU_PROJECT_REF`; en una conexión directa sería `c2_lector`.

Para probar el acceso del alumno, utiliza una copia privada de la configuración con esas credenciales y verifica las consultas de `consultas.sql`. La cuenta del alumno debe poder consultar las tablas del examen sin poder modificarlas.

### 5. Comprobar la actualización durante la revisión

Desde el SQL Editor de Supabase, con tu cuenta de docente, puedes completar una operación pendiente:

```sql
UPDATE public."C2_operaciones"
SET estado = 'Completada', tiempo_real_horas = 18.0
WHERE id_operacion = (
    SELECT MIN(id_operacion)
    FROM public."C2_operaciones"
    WHERE estado = 'Pendiente'
);
```

Esta consulta modifica una operación de práctica. Después del vencimiento de la caché y de una nueva ejecución, el dashboard debe mostrar el cambio. Para comprobarlo, utiliza filtros que incluyan esa operación.

## Evaluación

| Criterio | Puntos |
|---|---:|
| Conexión funcional, uso de Secrets y lectura desde Supabase | 6 |
| Relación de tablas e indicadores correctos | 3 |
| Tres gráficos claros y útiles | 3 |
| Filtros y organización del dashboard | 3 |
| Dos conclusiones operativas fundamentadas | 3 |
| Publicación y documentación | 2 |
| **Total** | **20** |

## Referencias técnicas

- [Conexiones PostgreSQL en Supabase](https://supabase.com/docs/guides/database/connecting-to-postgres)
- [Roles de PostgreSQL en Supabase](https://supabase.com/docs/guides/database/postgres/roles)
- [SQLConnection de Streamlit](https://docs.streamlit.io/develop/api-reference/connections/st.connections.sqlconnection)
- [Secrets en Streamlit Community Cloud](https://docs.streamlit.io/deploy/streamlit-community-cloud/deploy-your-app/secrets-management)
