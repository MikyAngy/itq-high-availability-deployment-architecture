# Evidencias de las prácticas 1.1 a 2.2

Las evidencias redactadas están en un PDF independiente por práctica, dentro de su carpeta evidencias:

- [1.1](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-1/evidencias/evidencia-redactada-1-1.pdf)
- [1.2](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-2/evidencias/evidencia-redactada-1-2.pdf)
- [1.3](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-3/evidencias/evidencia-redactada-1-3.pdf)

Las guías 2.1 y 2.2 no solicitan una redacción adicional. Sus salidas y logs se mantienen por separado.

## Qué entregar sin capturar

- 1.1: muestra de 200 solicitudes y salida de salud; interpretación en el PDF.
- 1.2: diff, compilación, ambas muestras; comparación únicamente en el PDF.
- 2.2: sus logs satisfacen el formato permitido por la guía; las capturas son opcionales.

## Capturas solicitadas

Las capturas obligatorias están en las guías de 1.3 y 2.1. No hace falta fotografiar interpretaciones, tablas, explicaciones ni instrucciones. Los comandos mostrar-evidencia presentan registros reales guardados, no vuelven a ejecutar las pruebas.

- [1.1: instrucciones y archivos](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-1/evidencias/LEEME-CAPTURAS.md)
- [1.2: instrucciones y archivos](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-2/evidencias/LEEME-CAPTURAS.md)
- [1.3: instrucciones y archivos](unidad-1-ha-architecture/02-laboratorio/laboratorio-clase-1-3/evidencias/LEEME-CAPTURAS.md)
- [2.1: instrucciones y archivos](unidad-2-kubernetes/02-laboratorio/laboratorio-clase-2-1/evidencias/LEEME-CAPTURAS.md)
- [2.2: instrucciones y archivos](unidad-2-kubernetes/02-laboratorio/laboratorio-clase-2-2/evidencias/LEEME-CAPTURAS.md)

## Estado de los servicios

Las prácticas 1.3, 2.1 y 2.2 siguen en los namespaces evidencias-1-3, evidencias-2-1 y evidencias-2-2. Los contenedores históricos de 1.1 y 1.2 ya se eliminaron. El namespace default se conservó. No se hicieron commits ni pushes de Git.

Para repetir los procesos en vivo, desde la raíz ejecuta recolectar-evidencias-k8s.ps1 con -Practica 1-3, 2-1 o 2-2. El último repite eliminación de un Pod, cambios de imagen y rollback; reemplaza sus logs. No ejecutes el paso Preparar otra vez.

Para eliminar únicamente los entornos de evidencias al terminar:

```powershell
kubectl --context docker-desktop delete namespace evidencias-1-3 evidencias-2-1 evidencias-2-2
```
