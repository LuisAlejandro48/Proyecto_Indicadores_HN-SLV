# Indicadores socioeconómicos HN-SLV

Dashboard interactivo para el análisis y comparación de indicadores
económicos, demográficos y sociales de Honduras y El Salvador.

El proyecto contiene 20 visualizaciones organizadas en cuatro secciones:

- PIB y Economía.
- Comercio exterior.
- Desarrollo humano y geográfico.
- Infraestructura y servicios.

## Tecnologías

- Grafana 13.3.2
- Infinity Datasource
- Docker
- Docker Compose
- Bash
- CSV
- GitHub

## Requisitos

- Docker instalado y en ejecución.
- Docker Compose.
- Bash, Git y curl.
- Conexión a Internet.

## Instalación

Clonar el repositorio:

```bash
git clone https://github.com/LuisAlejandro48/Proyecto_Indicadores_HN-SLV.git
cd Proyecto_Indicadores_HN-SLV
```

Ejecutar el script de instalación:

```bash
bash install.sh
```

Acceder desde el navegador:

http://localhost:3000

Credenciales iniciales:

- Usuario: admin
- Contraseña: admin

Cambiar la contraseña al iniciar sesión.

## Comandos adicionales

Iniciar el servicio:

```bash
docker compose up -d
```

Detener el servicio:

```bash
docker compose stop
```

Consultar los registros:

```bash
docker compose logs -f
```

## Fuentes de información

- Banco Mundial (WDI).
- Programa de las Naciones Unidas para el Desarrollo (PNUD).
- Instituto Nacional de Estadística de Honduras (INE).
- Banco Central de Reserva de El Salvador (BCR).

## Datos

Los archivos CSV se encuentran en el directorio data/.

El período general de análisis comprende los años 1980-2025.
La disponibilidad histórica depende de cada indicador.

Los datos faltantes no se consideran valores iguales a cero.

## Funcionamiento

Grafana consulta los archivos CSV alojados en GitHub mediante
el plugin Infinity. El dashboard y la fuente de datos se configuran
automáticamente durante la instalación.

No se requiere una base de datos externa.
