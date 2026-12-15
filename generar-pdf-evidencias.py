from pathlib import Path
import re
import math
from xml.sax.saxutils import escape
from reportlab.platypus import SimpleDocTemplate, Paragraph
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.pagesizes import A4

ROOT = Path(__file__).resolve().parent
U1 = ROOT / 'unidad-1-ha-architecture/02-laboratorio'
def metrics(filename):
    source = U1 / 'proyecto-base-unidad-01/catalog-service' / filename
    lines = source.read_text(encoding='utf-8-sig').splitlines()
    records = [re.match(r'^\d+\s+(\d{3})\s+([\d.]+)\s+(.*)$', line) for line in lines]
    assert all(records), 'Hay registros no reconocidos'
    times = sorted(float(record[2]) for record in records)
    return {'Total':len(lines), 'SUCCESS':sum('"status":"SUCCESS"' in line for line in lines),
            'DEGRADED_CACHE':sum('"status":"DEGRADED_CACHE"' in line for line in lines),
            'HTTP_no_200':sum(record[1] != '200' for record in records),
            'Promedio_s':f'{sum(times)/len(times):.6f}',
            'P95_s':f'{times[math.ceil(.95*len(times))-1]:.6f}', 'Maximo_s':f'{times[-1]:.6f}'}
a, b = metrics('availability-baseline.txt'), metrics('resilience-sample.txt')
explanation = ('Compilé catalog-service con Maven y construí una imagen Docker con Java 25 y la aplicación Quarkus. Publiqué mikyangy/catalog-service:1.0.0 en Docker Hub para que Kubernetes pudiera descargarla. '
'En el Deployment declaré la imagen y las probes de salud; el Service proporciona un punto de acceso interno hacia el Pod. Al aplicar los manifiestos, Kubernetes inició una réplica y obtuvo la imagen publicada. '
'La readiness probe consulta /ready cada cinco segundos para determinar si el Pod puede recibir tráfico. La liveness probe consulta /live cada diez segundos y permite reiniciar un contenedor que deje de responder según sus umbrales configurados. '
'Verifiqué el Pod en Running y READY 1/1, así como respuestas SUCCESS y DEGRADED_CACHE en /v1/products y respuestas UP en /health, /ready y /live. El acceso desde Windows se realizó mediante port-forward. '
'La recolección posterior se aisló en el namespace evidencias-1-3; se conservó la imagen original y se configuró imagePullPolicy Always para registrar los eventos de descarga.')

assert len(explanation.split()) <= 200
texts = {
'1-1': [
'Laboratorio 1.1. Interpretación de la línea base.',
f"La muestra original de 200 solicitudes contiene {a['SUCCESS']} respuestas SUCCESS y {a['HTTP_no_200']} respuestas distintas de HTTP 200. La disponibilidad HTTP observada fue de 73.5%. La latencia media fue de {a['Promedio_s']} segundos, con un percentil 95 de {a['P95_s']} segundos y un máximo de {a['Maximo_s']} segundos.",
'Las respuestas cercanas a tres segundos corresponden a la congestión simulada; los errores HTTP reflejan fallas simuladas de conexión con la base de datos. Sin los patrones de resiliencia, estos fallos llegan al consumidor. El resultado describe esta muestra aleatoria y sirve como referencia para 1.2; no constituye una garantía de disponibilidad futura.'
],
'1-2': [
'Laboratorio 1.2. Comparación con patrones de resiliencia.',
f"Línea base (1.1): {a['Total']} solicitudes; {a['SUCCESS']} SUCCESS; {a['DEGRADED_CACHE']} DEGRADED_CACHE; {a['HTTP_no_200']} respuestas HTTP distintas de 200. Disponibilidad HTTP: 73.5%. Latencia media: {a['Promedio_s']} s; P95: {a['P95_s']} s; máxima: {a['Maximo_s']} s.",
f"Con resiliencia (1.2): {b['Total']} solicitudes; {b['SUCCESS']} SUCCESS; {b['DEGRADED_CACHE']} DEGRADED_CACHE; {b['HTTP_no_200']} respuestas HTTP distintas de 200. Disponibilidad HTTP: 100%. Latencia media: {b['Promedio_s']} s; P95: {b['P95_s']} s; máxima: {b['Maximo_s']} s.",
'La muestra con resiliencia respondió sin errores HTTP: 15 solicitudes devolvieron datos primarios y 185 usaron DEGRADED_CACHE. El fallback mantuvo una respuesta disponible con datos simulados de caché; HTTP 200 no significa que todas las consultas a la base de datos hayan sido exitosas. La latencia media y el P95 disminuyeron frente a la línea base. Los tiempos incluyen el efecto combinado de timeout, reintentos, circuit breaker y fallback.',
'Fuente: availability-baseline.txt y resilience-sample.txt originales, ambos de 200 solicitudes. P95 calculado con el método de rango más próximo.'
],
'1-3': ['Laboratorio 1.3. Explicación técnica integrada.', explanation]
}
style=ParagraphStyle('Texto',fontName='Helvetica',fontSize=11,leading=15,spaceAfter=12)
for lab, paragraphs in texts.items():
    folder=U1 / f'laboratorio-clase-{lab}/evidencias'
    pdf=folder / f'evidencia-redactada-{lab}.pdf'
    SimpleDocTemplate(str(pdf),pagesize=A4,leftMargin=50,rightMargin=50,topMargin=50,bottomMargin=50).build([Paragraph(escape(t),style) for t in paragraphs])
    print(pdf)
