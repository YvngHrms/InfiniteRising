# Infinite Rising

*The floor never stops rising.*

Obby multijugador en Luau. Sube por las plataformas siguiendo las flechas. Gana quien alcanza la mayor altura antes de que termine la ronda. En caso de empate, cuenta quién llegó primero.

La [ficha de lanzamiento](release/LAUNCH.md) incluye la descripción en inglés, las imágenes, los ajustes de Roblox y las pruebas previas a la publicación.

## Probar en Roblox Studio

Abre [release/InfiniteRising.rbxlx](release/InfiniteRising.rbxlx) y pulsa **Play (F5)**. El lobby y la torre se construyen al iniciar el servidor. La vista de edición puede aparecer vacía. Usa los controles nativos de movimiento, cámara y salto. Al quedar eliminado puedes observar a los supervivientes con **Spectate**.

**Music on/off** controla la música de esta sesión. El juego reproduce [Infinite Void de APM Official](https://create.roblox.com/store/asset/1842960025) dentro de Roblox. El volumen se atenúa en el lobby. La pista se utiliza bajo la [licencia musical de Roblox para la plataforma](https://en.help.roblox.com/hc/en-us/articles/360000927163-Using-Licensed-Music-on-Roblox).

## Biomas y dificultad

Cada 100 m se alcanza una esquina con el color del nuevo bioma. El HUD indica el nivel y el nombre del entorno. Cada tramo de 100 m tiene 16 lados de cuatro saltos. La semilla decide el orden de los obstáculos, las curvas, la separación y el desnivel de los saltos.

| Altura | Bioma | Novedad |
| --- | --- | --- |
| 0 m | The Facility | Salida recta, zigzags, escaleras curvas y piedras |
| 100 m | Neon Abyss | Plataformas móviles, vigas giratorias y tramos mixtos |
| 200 m | Sky Ruins | Vigas estrechas y plataformas que se alternan con aviso |
| 300 m | Frozen Heights | Una plataforma móvil entre dos vigas |
| 400 m | The Void | Dos vigas conectadas por plataformas alternas |
| 500 m | Magma Core | Saltos desde plataformas móviles a una viga giratoria y de vuelta |

A los 600 m se repiten los entornos. La dificultad sigue aumentando. Las plataformas se estrechan, las curvas se acentúan y los obstáculos se mueven más rápido. Los ajustes se acercan gradualmente a límites que mantienen los saltos al alcance del personaje.

La lava espera cinco segundos en ambos modos. En **Classic** acelera cuando el líder se aleja y vuelve a su ritmo base al recuperar terreno. El margen para activar esa aceleración baja progresivamente de 20 m hacia 8,5 m. Si te detienes, la lava sigue subiendo.

## Desafío diario

En el lobby o tras una eliminación, usa **Pick Daily** para elegir el reto y **Pick Classic** para volver al modo clásico. La cuenta atrás indica el siguiente modo. Si hay jugadores con ambas preferencias, el servidor alterna los dos modos. La preferencia dura hasta la desconexión.

La fecha UTC de inicio de la ronda fija la semilla diaria en formato AAAAMMDD. La lava sigue una curva común, independiente del líder. Hay intentos ilimitados y un récord diario separado. Si se cruza la medianoche, el cambio se aplica a la siguiente ronda.

## Rise Coins y tienda

Al alcanzar 5 m en una ronda válida, ganas 2 monedas por participar y 1 por cada 5 m completos. Se suman 4 por mejorar el récord del modo y 5 por ganar. Llegar a 25 m en el reto diario concede 25 monedas adicionales una vez al día.

En **Shop**, compra y equipa estelas y auras con Rise Coins. Solo puedes llevar una apariencia activa. **Remove** la desactiva y **Equip** permite volver a usarla. En mando, L1 cambia la preferencia y R1 abre la tienda.

## Apariencias y Robux

En el archivo local de Studio, abre **Shop → Showcase → Try on**. Prueba Comet (estela con destellos), Star Shatter (efecto de eliminación), Prism (estela y aura) o VIP Eclipse (estela, aura y eliminación). **Remove** recupera tu estilo de Rise Coins. La selección de pase dura hasta la desconexión. La vista previa gratuita solo está disponible en Studio con el lugar local sin publicar.

Las ventas están desactivadas. Para una futura activación autorizada, configura `Monetization` en `src/shared/Config.luau` con el identificador de universo, el identificador de cada pase de la experiencia y, si se ofrece, el del producto de 100 Rise Coins. El precio mostrado procede de Roblox para cada jugador. Mantén los identificadores al pausar ventas con `Enabled = false` para reconocer propietarios y procesar recibos pendientes. Conserva la correspondencia entre producto y cantidad vendida. [Pases](https://create.roblox.com/docs/production/monetization/passes) · [Productos de desarrollador](https://create.roblox.com/docs/production/monetization/developer-products)

Antes de habilitar ventas, verifica en un entorno privado autorizado los permisos de los pases, el precio mostrado, la persistencia tras reconectar y la entrega única por recibo. El servidor confirma el producto tras guardar juntos el saldo y el identificador de compra en DataStore. [MarketplaceService.ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#ProcessReceipt)

### Creator Rewards

Roblox calcula las recompensas por participación diaria elegible automáticamente. Tras publicar, revisa las métricas de la experiencia en Creator Dashboard y comprueba por separado la elegibilidad de la cuenta para las recompensas por expansión de audiencia. [Condiciones de Creator Rewards](https://create.roblox.com/docs/creator-rewards)

## Estadísticas y clasificaciones

En el lobby o tras una eliminación, abre **Rankings** para comparar récords de los jugadores conectados. **Global** y **Daily** muestran las diez mejores alturas guardadas de cada modo, con una actualización cada 90 s. En local, **Daily** muestra los récords diarios del servidor. En mando, Y abre o cambia de tabla y B la cierra.

- **Session only** indica que los datos, incluidas las monedas y compras, duran hasta la desconexión. Es el estado esperado en el archivo local. También se usa si falla la carga, para proteger los datos existentes.
- **Saving enabled** indica que se cargó el perfil. El servidor guarda récord, partidas iniciadas y victorias al acabar una ronda, periódicamente si hay cambios, al salir y al cerrar el servidor. **Save pending** señala un fallo de escritura pendiente de reintento.
- Para comprobar la persistencia real, usa una experiencia de prueba privada publicada y separada con acceso de Studio a API Services. Juega con la misma cuenta en dos sesiones y compara las estadísticas. El juego distingue los ámbitos `Studio` y `Live`. Consulta la [guía de DataStore de Roblox](https://create.roblox.com/docs/cloud-services/data-stores#enable-studio-access).

## Generar el lugar y sincronizar cambios

Desde PowerShell, con Rojo 7.8.1 en su ubicación actual:

```powershell
Set-Location -LiteralPath 'C:\Proyectos\RobloxStudio\Infinite Rising'
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' build default.project.json -o release\InfiniteRising.rbxlx
```

El archivo generado se excluye de Git. Para iterar en Studio, abre ese lugar, ejecuta el siguiente comando desde la misma carpeta y conecta el plugin Rojo a `localhost:34872` en modo edición. Inicia una prueba nueva tras sincronizar. Detén el servidor con Ctrl+C.

```powershell
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' serve default.project.json
```

## Ajustes de prueba

Edita `src/shared/Config.luau` y recompila o sincroniza. Las distancias internas usan studs. Dos studs equivalen a un metro de juego.

- `Round.Duration` fija el límite en segundos, inicialmente 480.
- `Round.FixedSeed` acepta un entero para repetir la torre clásica. Con `nil` se elige otra semilla. Durante Play puedes consultar los atributos `Seed` y `Mode` en `ReplicatedStorage/InfiniteRising/Round`.
- `Rewards` define las ganancias y el objetivo diario. `Cosmetics` contiene los identificadores internos persistentes, precios y colores de la tienda.
- `Tower.MovingEnabled = false` permite probar las mismas secciones con plataformas fijas. Desde 100 m pueden aparecer vigas giratorias y tramos mixtos. Desde 200 m, cuando un panel alterno se vuelve ámbar, sigue la flecha hacia el panel sólido. Hay 1,6 s de margen.
- En modo espectador se muestra primero al jugador que está más alto. Usa **Previous**, **Next** y **Lobby** para cambiar de vista. Con mando, usa Y, X y B respectivamente.
- `BiomeMeters`, `Biomes`, `difficultyFor` y `Lava` controlan la progresión. La subida media por salto depende de `StudsPerMeter`, `SegmentsPerBiome` y `Steps`. Revalida los saltos si modificas esos valores. El sonido de lava queda desactivado hasta disponer de un recurso autorizado.
