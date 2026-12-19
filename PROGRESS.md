# Infinite Rising

## Estado

Fase 6 preparada localmente. Juego sin publicar. Ventas desactivadas, identificadores sin asignar. Pendientes las pruebas en dispositivos y con servicios reales.

- Lobby, rondas individuales o compartidas, personajes sin colisión mutua, eliminación, espectador y resultados. El servidor calcula máximos, partidas y victorias. El cliente lee atributos replicados.
- Torre incremental con semilla, nueve patrones en Obstacles.luau, cinco dificultades, dos biomas y lava. Cada tramo ocupa un lado del núcleo y termina en un giro. Se eliminan los tramos sumergidos. Límite de 128 tramos, 4096 studs y 480 segundos.
- HUD en inglés. Dos studs por metro de juego. Neon Abyss, tramos móviles, giros y combinaciones desde 100 m. Vigas estrechas y plataformas alternas desde 200 m. Config.luau concentra los ajustes.
- Fase 2. Selección sin repetir hasta agotar los patrones disponibles. Las semillas anteriores pueden producir recorridos distintos. Plataformas más amplias, lava con 5 s de gracia y máximo de 4,8 studs/s. Lobby con cuenta atrás, efectos de bioma y proximidad, HUD compacto, avisos de récord y espectador con selección anterior/siguiente.

- DataService guarda perfiles en décimas de metro con UpdateAsync y contadores por sesión para deduplicar reintentos. Ámbitos Studio y Live separados. Si falla la carga se juega en memoria. Rankings publica la tabla del servidor y los top 10 clásico y diario de OrderedDataStore cada 90 s. RoundService limita el ascenso y comprueba apoyos en la torre.
- Fase 4. La semilla diaria usa AAAAMMDD UTC. Mismo recorrido y curva de lava para todos. Preferencias mixtas alternan modos entre rondas. Profile migra v1 a v2 y combina monedas, récord diario, inventario y estilo activo. El servidor calcula las recompensas y valida LobbyAction. Config.Rewards y Config.Cosmetics definen la economía y las cinco apariencias.
- Fase 5. Commerce verifica pases y tramita ProcessReceipt. PremiumShop muestra cuatro estilos en Studio local y consulta precios en experiencias autorizadas. El producto opcional concede 100 Rise Coins. Profile conserva cada PurchaseId en purchases junto al crédito, separado de los contadores de sesión. La propiedad de los pases se consulta en Roblox. Config.Monetization controla las ventas.
- Fase 6. Elimination muestra el impacto antes de resultados, también al último jugador y con movimiento reducido. Music reproduce Infinite Void de APM Official por AudioPlayer. La torre solo actualiza los tramos animados. La carpeta release contiene el material de publicación.

## Comprobaciones y límites

Rojo 7.8.1 generó InfiniteRising.rbxlx. Se verificaron 21 scripts. En Studio se comprobó la señal de la pista con AudioAnalyzer, el silencio y los cambios de volumen. Pruebas aisladas con 1 y 12 participantes simulados, tres tamaños de interfaz y los efectos normal, Star Shatter, VIP Eclipse y movimiento reducido. Simulación de 480 s por modo con hasta 118 tramos en clásico y 124 en diario, límite 128.

El lugar local funciona en modo Session only. Las pruebas aisladas usan servicios simulados para perfiles y compras. Siguen pendientes las sesiones reales de juego, la persistencia, la latencia y la comprobación de la cuenta.

## Siguiente tarea

Reabrir el archivo local actualizado y completar las pruebas de release/LAUNCH.md. Verificar sobre todo la animación al tocar lava y la mezcla de música. Se necesita autorización específica para publicar, crear productos, habilitar cobros o pagar tasas.
