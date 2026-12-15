# Evidencias de 2.2

La práctica acepta capturas O logs de despliegue, probes, autocuración y actualización. Los logs ya están guardados. Si deseas acompañarlos con capturas, usa solo las cuatro de abajo; no necesitas capturar el resumen redactado de tráfico ni el rollback adicional.


Ejecuta un comando por captura desde la raíz del repositorio. Guarda los PNG con los nombres de la lista inferior. Si una salida no cabe, usa sufijos -a, -b.

```powershell
Set-Location 'C:\Users\PC\Documents\School\NineSemester\itq-high-availability-deployment-architecture'
.\mostrar-evidencia.ps1 -Practica 2.2 -Captura 1
.\mostrar-evidencia.ps1 -Practica 2.2 -Captura 2
.\mostrar-evidencia.ps1 -Practica 2.2 -Captura 3
.\mostrar-evidencia.ps1 -Practica 2.2 -Captura 4
```

- Comando 1: guardar en `C:\Users\PC\Documents\School\NineSemester\itq-high-availability-deployment-architecture\unidad-2-kubernetes\02-laboratorio\laboratorio-clase-2-2\evidencias\01-despliegue.png`
- Comando 2: guardar en `C:\Users\PC\Documents\School\NineSemester\itq-high-availability-deployment-architecture\unidad-2-kubernetes\02-laboratorio\laboratorio-clase-2-2\evidencias\02-probes.png`
- Comando 3: guardar en `C:\Users\PC\Documents\School\NineSemester\itq-high-availability-deployment-architecture\unidad-2-kubernetes\02-laboratorio\laboratorio-clase-2-2\evidencias\03-autocuracion.png`
- Comando 4: guardar en `C:\Users\PC\Documents\School\NineSemester\itq-high-availability-deployment-architecture\unidad-2-kubernetes\02-laboratorio\laboratorio-clase-2-2\evidencias\04-rolling-update.png`
