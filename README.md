# Infinite Rising

*The floor never stops rising.*

Obby multijugador en Luau. Sube por las plataformas siguiendo las flechas. Gana quien alcanza la mayor altura antes de que termine la ronda. En caso de empate, cuenta quién llegó primero. Los récords duran la sesión.

## Probar en Roblox Studio

Abre `InfiniteRising.rbxlx` y pulsa **Play (F5)**. El lobby y la torre se construyen al iniciar el servidor. La vista de edición puede aparecer vacía. Usa los controles nativos de movimiento, cámara y salto. Al quedar eliminado puedes observar a los supervivientes con **Spectate**.

## Generar el lugar y sincronizar cambios

Desde PowerShell, con Rojo 7.8.1 en su ubicación actual:

```powershell
Set-Location -LiteralPath 'C:\Proyectos\RobloxStudio\Infinite Rising'
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' build default.project.json -o InfiniteRising.rbxlx
```

El archivo generado se excluye de Git. Para iterar en Studio, abre ese lugar, ejecuta el siguiente comando desde la misma carpeta y conecta el plugin Rojo a `localhost:34872` en modo edición. Inicia una prueba nueva tras sincronizar. Detén el servidor con Ctrl+C.

```powershell
& '..\rojo-7.8.1-windows-x86_64\rojo.exe' serve default.project.json
```

## Ajustes de prueba

Edita `src/shared/Config.luau` y recompila o sincroniza. Las distancias internas usan studs. Dos studs equivalen a un metro de juego.

- `Round.Duration` fija el límite en segundos, inicialmente 480.
- `Round.FixedSeed` acepta un entero para repetir la torre. Con `nil` se elige otra semilla. Durante Play puedes consultar el atributo `Seed` en `ReplicatedStorage/InfiniteRising/Round`.
- `Tower.MovingEnabled = false` permite probar las mismas secciones con plataformas fijas.
- `Difficulty`, `Biomes` y `Lava` controlan la progresión. El sonido de lava queda desactivado hasta disponer de un recurso autorizado.
