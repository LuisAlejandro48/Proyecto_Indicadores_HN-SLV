#!/usr/bin/env python3
"""Descarga WDI oficial y conserva los registros originales. Python 3, sin dependencias."""
import csv, json, urllib.request, pathlib, sys, decimal
D=decimal.Decimal
SERIES=[('NY.GDP.PCAP.CD','PIB per cápita (USD)','USD por habitante',1),('NY.GDP.MKTP.KD','PIB real (USD constantes de 2015)','millones USD constantes de 2015',1000000),('NY.GDP.MKTP.KD.ZG','Crecimiento real del PIB (%)','%',1),('BX.TRF.PWKR.CD.DT','Remesas personales recibidas (millones USD)','millones USD',1000000),('BX.TRF.PWKR.DT.GD.ZS','Remesas personales recibidas (% PIB)','%',1),('FP.CPI.TOTL.ZG','Inflación anual (%)','%',1),('SL.UEM.TOTL.ZS','Desempleo (% fuerza laboral)','%',1)]
base=pathlib.Path(sys.argv[1] if len(sys.argv)>1 else 'data/')
out=base.with_name('indicadores_economicos_ampliados.csv')
with base.open(encoding='utf-8-sig',newline='') as f:
 r=csv.DictReader(f); fields=r.fieldnames; rows=list(r)
keys={(r['anio'],r['pais'],r['indicador']) for r in rows}
audit=[]
for code,name,unit,div in SERIES:
 url=f'https://api.worldbank.org/v2/country/HND;SLV/indicator/{code}?format=json&date=1980:2025&per_page=200&source=2'
 with urllib.request.urlopen(url,timeout=60) as response: payload=json.load(response,parse_float=D)
 if not isinstance(payload,list) or len(payload)!=2 or not isinstance(payload[1],list) or payload[0]['pages']!=1: raise RuntimeError(f'Respuesta inesperada: {code}')
 for item in payload[1]:
  if item['value'] is None: continue
  country={'HND':'Honduras','SLV':'El Salvador'}[item['countryiso3code']]; year=item['date']; key=(year,country,name)
  if key in keys: raise ValueError(f'Duplicado: {key}')
  keys.add(key); value=D(item['value'])/D(div)
  rows.append(dict(fecha=year+'-01-01',anio=year,pais=country,categoria='Economía',indicador=name,valor=str(value.quantize(D('0.000001'))),unidad=unit))
  audit.append(dict(anio=year,pais=country,indicador=name,codigo_wdi=code,valor_original=str(item['value']),factor_divisor=div,fuente=url))
 print(code, sum(x['codigo_wdi']==code for x in audit))
with out.open('w',encoding='utf-8',newline='') as f:
 w=csv.DictWriter(f,fieldnames=fields); w.writeheader(); w.writerows(rows)
with out.with_name('fuentes_indicadores_economicos.csv').open('w',encoding='utf-8',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(audit[0])); w.writeheader(); w.writerows(audit)
print(out, len(rows),'registros')

#TODO
# Procesamiento de indicadores socioeconomicos
