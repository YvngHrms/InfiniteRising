# Infinite Rising

## Estado

Fase 7 preparada localmente. Juego sin publicar. Ventas desactivadas, identificadores sin asignar. Pendientes las pruebas en dispositivos y con servicios reales.

- Lobby, rondas individuales o compartidas, personajes sin colisión mutua, eliminación, espectador y resultados. El servidor calcula máximos, partidas y victorias. El cliente lee atributos replicados.
- Torre incremental con semilla, doce patrones en Obstacles.luau y seis biomas. Cada tramo ocupa un lado del núcleo y termina en un giro. Se eliminan los tramos sumergidos. Límite de 128 tramos, 4096 studs y 480 segundos.
- HUD en inglés. Dos studs por metro de juego. Config.luau concentra los ajustes.
- Fase 2. Selección sin repetir hasta agotar los patrones disponibles. Lava con 5 s de gracia. Lobby con cuenta atrás, efectos de bioma y proximidad, HUD compacto, avisos de récord y espectador con selección anterior/siguiente.

- DataService guarda perfiles en décimas de metro con UpdateAsync y contadores por sesión para deduplicar reintentos. Ámbitos Studio y Live separados. Si falla la carga se juega en memoria. Rankings publica la tabla del servidor y los top 10 clásico y diario de OrderedDataStore cada 90 s. RoundService limita el ascenso y comprueba apoyos en la torre.
- Fase 4. La semilla diaria usa AAAAMMDD UTC. Mismo recorrido y curva de lava para todos. Preferencias mixtas alternan modos entre rondas. Profile migra v1 a v2 y combina monedas, récord diario, inventario y estilo activo. El servidor calcula las recompensas y valida LobbyAction. Config.Rewards y Config.Cosmetics definen la economía y las cinco apariencias.
- Fase 5. Commerce verifica pases y tramita ProcessReceipt. PremiumShop muestra cuatro estilos en Studio local y consulta precios en experiencias autorizadas. El producto opcional concede 100 Rise Coins. Profile conserva cada PurchaseId en purchases junto al crédito, separado de los contadores de sesión. La propiedad de los pases se consulta en Roblox. Config.Monetization controla las ventas.
- Fase 6. Elimination muestra el impacto antes de resultados, también al último jugador y con movimiento reducido. Music reproduce Infinite Void de APM Official por AudioPlayer. La torre solo actualiza los tramos animados. La carpeta release contiene el material de publicación.
- Fase 7. Cambio de bioma cada 100 m. Tras Magma Core se repite el entorno con dificultad creciente. Curvas, alturas y distancias variables con semilla. Las rutas de versiones anteriores pueden cambiar. Classic reduce el margen del líder y limita la velocidad a 8,5 studs/s. Daily usa una curva fija con máximo de 5,85 studs/s. HUD con nivel y avisos. Ficha y pasos manuales en release/LAUNCH.md.

## Comprobaciones y límites

Rojo 7.8.1 generó release/InfiniteRising.rbxlx. Se cotejaron y compilaron 21 scripts. En fases anteriores se comprobó la señal de la pista con AudioAnalyzer, el silencio y los cambios de volumen. Pruebas aisladas con 1 y 12 participantes simulados y los efectos normal, Star Shatter, VIP Eclipse y movimiento reducido.

Fase 7. Pruebas aisladas de semillas, 12 patrones, apoyos alternos y avisos del HUD en tres tamaños. En 81.920 saltos calculados con 64 semillas y 20 niveles, el margen teórico mínimo fue de 1,58 studs a velocidad de carrera. Simulación de 480 s a la tasa máxima validada con hasta 11 tramos en Classic y 93 en Daily, límite 128. No se simuló la física real del avatar ni de los motores.

El lugar local funciona en modo Session only. Las pruebas aisladas usan servicios simulados para perfiles y compras. Siguen pendientes las sesiones reales de juego, la persistencia, la latencia y la comprobación de la cuenta.

## Siguiente tarea

Abrir release/InfiniteRising.rbxlx y completar las pruebas de release/LAUNCH.md. La raíz conserva la copia guardada desde Studio. Priorizar saltos en movimiento, transiciones de bioma, presión de la lava con varios jugadores y controles táctiles. Se necesita autorización específica para publicar, crear productos, habilitar cobros o pagar tasas.
