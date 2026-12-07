# Indicadores socioeconómicos HN-SLV

Dashboard interactivo para el análisis y comparación de indicadores económicos, demográficos y sociales de Honduras y El Salvador.

El proyecto contiene 20 visualizaciones organizadas en cuatro secciones:

- PIB y Economía.
- Comercio exterior.
- Desarrollo humano y geográfico.
- Infraestructura y servicios.

## Acceso directo al dashboard

Si no desea o no puede instalar Docker, puede acceder al dashboard directamente desde el navegador:

**[Visualizar dashboard](https://indicadores-hn-slv.onrender.com/)**

No requiere instalación de software, registro ni inicio de sesión.

El servicio está alojado en Render. Debido a las limitaciones del alojamiento gratuito, la primera carga puede tardar aproximadamente un minuto si el servidor se encuentra inactivo.

## Instalación automática

No es necesario instalar Git, Grafana ni Docker previamente. El instalador descarga el proyecto e instala Docker cuando no está disponible, siempre que el sistema sea compatible.

Se requiere conexión a Internet, permisos de administrador cuando corresponda y que el puerto 3000 esté disponible.

### Linux y macOS

Ejecutar en la terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV/main/setup.sh -o setup.sh && bash setup.sh
```

Sistemas operativos previstos:

- Ubuntu.
- Debian.
- Rocky Linux.
- macOS Intel.
- macOS Apple Silicon.

En Linux se utiliza Docker Engine. En macOS se utiliza Docker Desktop.

En algunos equipos puede ser necesario completar la configuración inicial de Docker y ejecutar nuevamente el instalador.

### Windows

Ejecutar en PowerShell:

```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV/main/setup.ps1" -OutFile setup.ps1
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Se requiere virtualización habilitada y Windows compatible con Docker Desktop.

El instalador utiliza Windows Package Manager (winget) cuando Docker no está instalado. Puede ser necesario reiniciar el equipo.

## Acceso

Una vez completada la instalación, acceder desde el navegador:

http://localhost:3000

Credenciales iniciales:

| Usuario | Contraseña |
|---------|------------|
| admin   | admin      |

Cambiar la contraseña al iniciar sesión.

El dashboard se encuentra en Dashboards > Indicadores Socioeconómicos.

## Instalación manual

Si Docker y Docker Compose ya están instalados:

```bash
git clone https://github.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV.git
cd Proyecto_Indicadores_HN-SLV
bash install.sh
```

En Windows también se puede iniciar el proyecto mediante:

```powershell
docker compose up -d
```

## Tecnologías

- Grafana OSS 13.3.2
- Infinity Datasource
- Docker
- Docker Compose V2
- Bash
- PowerShell
- CSV
- GitHub

## Estructura del proyecto

```text
Proyecto_Indicadores_HN-SLV/
├── data/
├── dashboards/
│   └── indicadores.json
├── provisioning/
│   ├── dashboards/
│   │   └── dashboards.yml
│   └── datasources/
│       └── infinity.yml
├── docker-compose.yml
├── install.sh
├── setup.sh
├── setup.ps1
├── README.md
└── .gitignore
```

## Iniciar el proyecto después de la instalación

No es necesario ejecutar nuevamente el instalador.

Con Docker iniciado, ejecutar el siguiente comando desde cualquier ubicación de la terminal:

```bash
docker compose -f "$HOME/Proyecto_Indicadores_HN-SLV/docker-compose.yml" up -d
```

Este comando funciona en macOS, Linux y Windows PowerShell, siempre que el proyecto se encuentre en la ruta predeterminada de instalación.

Acceder al dashboard desde el navegador:

http://localhost:3000

Los servicios se ejecutan en segundo plano, por lo que se puede cerrar la terminal sin detener Grafana.

## Comandos adicionales

Iniciar Grafana:

```bash
docker compose up -d
```

Detener Grafana:

```bash
docker compose stop
```

Reiniciar Grafana:

```bash
docker compose restart
```

Consultar los registros:

```bash
docker compose logs -f
```

Consultar el estado del contenedor:

```bash
docker compose ps
```

## Instalación en servidores Linux

Por defecto, Grafana solo permite conexiones locales mediante el puerto 3000.

Para acceder desde otro equipo sin exponer el servicio a la red, se puede utilizar un túnel SSH:

```bash
ssh -L 3000:127.0.0.1:3000 usuario@IP_DEL_SERVIDOR
```

En distribuciones como Rocky Linux, puede ser necesario ajustar las etiquetas SELinux de los directorios montados en Docker. No es necesario desactivar SELinux.

## Fuentes de información

- Banco Mundial (WDI).
- Programa de las Naciones Unidas para el Desarrollo (PNUD).
- Instituto Nacional de Estadística de Honduras (INE).
- Banco Central de Reserva de El Salvador (BCR).

## Datos

Los archivos CSV se encuentran en el directorio data/.

El período general de análisis comprende los años 1980-2025. La disponibilidad histórica depende de cada indicador.

Los datos faltantes no se consideran valores iguales a cero.

## Funcionamiento

Grafana consulta los archivos CSV alojados en GitHub mediante el plugin Infinity.

El dashboard y la fuente de datos se configuran automáticamente durante la instalación.

No se requiere una base de datos externa.


