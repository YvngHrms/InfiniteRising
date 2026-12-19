# Infinite Rising

## Estado

Fase 0 completa. Fase 1 implementada, pendiente de aceptación manual en Roblox Studio. El repositorio de GitHub se clonó vacío. Cambios locales, sin publicar.

- Lobby y récords de sesión, rondas individuales o compartidas, personajes sin colisión mutua, eliminación, espectador y resultados. El servidor calcula máximos, partidas y victorias. El cliente lee atributos replicados.
- Torre incremental con semilla, seis patrones en Obstacles.luau, cinco dificultades, dos biomas y lava. Cada tramo ocupa un lado del núcleo y termina en un giro. Se eliminan los tramos sumergidos. Límite de 128 tramos, 4096 studs y 480 segundos.
- HUD en inglés. Dos studs por metro de juego. Neon Abyss y plataformas móviles desde 100 m, vigas desde 200 m. Config.luau concentra los ajustes.

## Comprobaciones y límites

Rojo 7.8.1 generó InfiniteRising.rbxlx. Se cotejaron los 11 scripts incrustados con sus fuentes. Modelo geométrico sin física de Studio: hueco longitudinal máximo de 4,5 studs, alcance teórico con carrera de 6,77 studs a la mayor subida. Una simulación de 480 s a 7,5 studs/s de ascenso alcanzó 107 tramos activos.

Sin ejecución en Studio. Quedan por validar la física, la cámara, la interfaz y la consola. Si las plataformas móviles no transportan bien al avatar, probar Tower.MovingEnabled = false. Audio pendiente de un recurso autorizado. Estadísticas solo en memoria. Fases 2 a 6 pendientes.

## Siguiente tarea

El usuario probará el lugar según README.md. Corregir primero los fallos que reporte antes de iniciar la fase 2.

1. Play solo. Probar saltos, caída, lava, récord, resultados y reinicio con otra semilla. Revisar Output y que solo exista un Course durante la ronda.
2. Repetir con Round.FixedSeed constante. Comparar recorrido, comprobar los cambios en 100 y 200 m y el transporte de las plataformas. Acortar Round.Duration para probar el límite.
3. Probar con dos clientes, entrada tardía, espectador, desconexión y colisiones. Revisar HUD en móvil y mando.
