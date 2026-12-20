# Infinite Rising

Versión local de lanzamiento. Abre [InfiniteRising.rbxlx](InfiniteRising.rbxlx) en Roblox Studio y pulsa **Play**. La torre aparece al comenzar la partida.

## Ficha en inglés

**Nombre** · Infinite Rising

**Descripción**

The floor never stops rising.

Race rising lava through six biomes. Every 100 meters the scenery changes and the climb gets harder. Leap onto moving platforms, time the spinning beams and follow the arrows all the way to Magma Core. The tower keeps going after that. Miss a jump? Your highest point still counts.

- Classic — race a new tower every round, solo or with friends.
- Daily — take on the same route as everyone else. Reach 25 meters for a daily bonus and keep trying to beat your best.
- Collect Rise Coins to unlock trails and auras. Every player jumps the same.

How high can you climb before the lava catches you?

## Material gráfico

| Uso | Archivo | Tamaño |
| --- | --- | --- |
| Icono | [Icon.png](Icon.png) | 512 × 512 |
| Miniatura principal | [TheFacility.jpg](TheFacility.jpg) | 1920 × 1080 |
| Miniatura alternativa | [NeonAbyss.jpg](NeonAbyss.jpg) | 1920 × 1080 |

Las ilustraciones representan los dos primeros biomas. El personaje de portada es una creación promocional. El juego usa el avatar del jugador.

## Cómo ver la ficha y publicar a mano

1. **Revisa los materiales locales.** Abre las imágenes de la tabla y lee la descripción de arriba. La página que ven los jugadores se genera en Roblox al guardar la experiencia en la nube.
2. **Sube la primera versión en privado.** Abre [InfiniteRising.rbxlx](InfiniteRising.rbxlx) en Studio. Si tenías otra versión abierta, guarda aparte cualquier cambio manual que quieras conservar. Con la prueba detenida, elige **File → Publish**. En **Game details**, revisa el propietario, añade el nombre, la descripción, el género, el icono y la miniatura principal. Pulsa **Save** y mantén el acceso privado mientras pruebas. Si ya existe la experiencia, usa **File → Publish As** para seleccionar el lugar inicial correcto y comprueba el destino antes de sobrescribirlo. [Guía de publicación](https://create.roblox.com/docs/production/publishing/publish-games-and-places)
3. **Abre la ficha real.** En [Creator Dashboard](https://create.roblox.com/dashboard/creations), busca la tarjeta de Infinite Rising. Pulsa **⋯ → Copy URL** y abre la dirección en el navegador con tu cuenta de creador. Ahí verás la página previa al botón de jugar. [Cómo obtener el enlace](https://create.roblox.com/docs/projects/configure-games)
4. **Edita la presentación.** Revisa el nombre y la descripción en [Basic Info](https://create.roblox.com/docs/projects). Para cambiar el [icono](https://create.roblox.com/docs/production/publishing/experience-icons), entra en **Configurations → Places → lugar inicial con estrella → Icon → Image → Change**. En [Thumbnails](https://create.roblox.com/docs/production/publishing/thumbnails), usa **Experience Detail Page** para ordenar las dos imágenes y **Home Page** para elegir las miniaturas de inicio. Espera la moderación y vuelve a abrir la ficha.
5. **Abre el acceso cuando termines las pruebas.** En Studio, usa **File → Publish → Continue**, responde al cuestionario según el contenido real y confirma con **Publish**. En Creator Dashboard, revisa **Publish settings → Manage Audience → Manage access → Public**. Para permitir la entrada a todos los usuarios que cumplan los requisitos, desactiva la restricción **Friends** y pulsa **Save Changes**. Comprueba los [requisitos de audiencia](https://create.roblox.com/docs/production/publishing/publish-games-and-places#release-requirements) antes de aceptar cualquier coste.

## Configuración en Creator Dashboard

| Campo | Valor previsto |
| --- | --- |
| Nombre e idioma de origen | Infinite Rising · Inglés |
| Género | Obby & Platformer |
| Acceso | Gratuito. Privado durante las pruebas |
| Jugadores | 12 por servidor. Admite juego individual |
| Dispositivos | Ordenador, teléfono, tableta y consola, después de probar cada uno |
| Tienda | Rise Coins activas. Robux desactivados |
| Audio | Infinite Void, APM Official. Uso dentro de Roblox |

[Configuración comercial y licencia musical](../README.md) · [Pista en Creator Store](https://create.roblox.com/store/asset/1842960025)

## Requisitos para publicar

La cuenta y la audiencia deben verificarse en Creator Dashboard. Para el acceso de mayores de 16 años y amistades de confianza, Roblox exige una cuenta en regla con al menos dos días de antigüedad, comprobación de edad y respuesta a la pregunta inicial sobre contenido restringido. Completa el cuestionario con el contenido real del juego, incluidas las eliminaciones por lava.

Para incluir Roblox Kids y Select, revisa también la verificación de identidad correspondiente a la edad, la autenticación en dos pasos, la clasificación de contenido admitida y la evaluación del juego. Comprueba si cumples la vía de suscripción Plus o Premium durante dos meses consecutivos o la alternativa de pago. Verifica los requisitos vigentes y el coste antes de elegir audiencia. [Requisitos oficiales de lanzamiento](https://create.roblox.com/docs/production/publishing/publish-games-and-places#release-requirements)

## Comprobaciones antes de abrir el acceso

- [x] Generar el lugar con Rojo y cotejar los 21 scripts incluidos con sus fuentes.
- [x] Comprobar dimensiones y tamaño de los tres archivos gráficos.
- [x] Verificar la carga de la música, señal, bucle y silencio mediante AudioAnalyzer.
- [x] Simular en Luau el final de ronda con 1 y 12 participantes, los estados del HUD en tres tamaños y 480 segundos de generación en cada modo.
- [x] Calcular los márgenes de 81.920 saltos con 64 semillas y comprobar los cambios de bioma y la repetibilidad del recorrido en pruebas aisladas.
- [ ] En Play, cruzar los 100 y 200 m. Comprobar la visibilidad de las plataformas, los giros y el aviso de cambio de bioma. Probar los tramos avanzados, en especial las plataformas móviles junto a la viga giratoria. Verificar el margen de la lava tras una pausa y al perder al líder.
- [ ] En Play, dejar que la lava alcance al personaje. Comprobar que aparecen el pulso naranja y ELIMINATED antes de los resultados. Repetir con Shop → Showcase → Star Shatter y VIP Eclipse. Con movimiento reducido debe mantenerse el texto.
- [ ] Escuchar la música en lobby y torre. Probar Music off y Music on antes y después de reaparecer.
- [ ] En Server & Clients, probar al menos dos clientes. Comprobar saltos simultáneos, ausencia de empujones, entrada tardía, cambio de espectador, desconexión del líder y nueva ronda.
- [ ] En teléfono, tableta y mando, probar música, controles de salto, tienda, clasificaciones y cambio de modo. Revisar legibilidad y rendimiento en una partida larga.
- [ ] En una experiencia privada de prueba autorizada, verificar registros con dos sesiones, saldo, equipamiento, récord diario, clasificación y mensajes de Output. Comprobar la pista en un cliente conectado.
- [ ] Revisar propietario, capacidad de 12 jugadores, dispositivos, ficha, moderación de imágenes, cuestionario y audiencia. Mantener los cobros desactivados hasta validar por separado los productos autorizados.
- [ ] Obtener autorización para publicar antes de cambiar el acceso. Comprobar Creator Rewards en el panel de la experiencia tras el lanzamiento.

## Reconstrucción

Desde la raíz del proyecto, con Studio cerrado para ese archivo, ejecuta en PowerShell:

```powershell
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' build default.project.json -o release\InfiniteRising.rbxlx
```

El lugar es un resultado de compilación excluido de Git. Las fuentes y las imágenes permiten reconstruir la entrega.
