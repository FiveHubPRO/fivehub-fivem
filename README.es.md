<h1 align="center">FiveHub – Recurso FiveM (Lua)</h1>

<p align="center">
  <a href="./README.md">English</a> • <b>Español</b>
</p>

Cliente de la API FiveHub para FiveM. Permite listar, obtener, eliminar recursos y obtener URLs firmadas desde el servidor. Pensado para usarse desde otros recursos vía **exports**.

## Requisitos

- **API Key** de FiveHub (Dashboard → API Key).
- **Opcional**: `X-Organization-Id` si el usuario tiene varias organizaciones.

## Instalación

1. Copia la carpeta `fivem` (o su contenido) dentro de `resources` de tu servidor FiveM, por ejemplo:
   ```
   resources/
     fivehub/
       fxmanifest.lua
       config.lua
       server.lua
   ```
2. Configura las convars en `server.cfg` (o edita `config.lua`):

```cfg
set fivehub:baseUrl "https://fivehub.pro"
set fivehub:apiKey "tu-api-key"
set fivehub:organizationId "org-id-opcional"
```

3. Arranca el recurso en `server.cfg`:

```cfg
ensure fivehub
```

## Uso desde otro recurso

Todas las funciones son **server-side** y usan callbacks con la forma `(err, result)`.

### Listar recursos

```lua
exports.fivehub:ListAssets(function(err, data)
  if err then
    print("Error: " .. tostring(err))
    return
  end
  -- data.assets, data.total, data.limit, data.offset
  for _, asset in ipairs(data.assets) do
    print(asset.id, asset.name, asset.publicUrl)
  end
end)

-- Con paginación
exports.fivehub:ListAssets({ limit = 20, offset = 0 }, function(err, data)
  if err then return end
  -- ...
end)
```

### Obtener un recurso por ID

```lua
exports.fivehub:GetAsset("asset-id-aqui", function(err, asset)
  if err then
    print("Error: " .. tostring(err))
    return
  end
  print(asset.name, asset.publicUrl, asset.size)
end)
```

### Obtener URL firmada (temporal)

Útil para enlaces con expiración. `expiresIn` en segundos (por defecto 3600).

```lua
exports.fivehub:GetAssetUrl("asset-id", 7200, function(err, data)
  if err then return end
  -- data.url, data.expiresIn, data.asset
  print("URL válida por " .. data.expiresIn .. " segundos: " .. data.url)
end)

-- Sin segundo argumento: 3600 segundos por defecto
exports.fivehub:GetAssetUrl("asset-id", function(err, data)
  if err then return end
  print(data.url)
end)
```

### Eliminar un recurso

```lua
exports.fivehub:DeleteAsset("asset-id-aqui", function(err)
  if err then
    print("Error: " .. tostring(err))
    return
  end
  print("Eliminado correctamente")
end)
```

## Exports disponibles

| Export           | Argumentos                    | Callback        | Descripción                          |
|------------------|-------------------------------|-----------------|--------------------------------------|
| `ListAssets`     | `[options], cb`               | `(err, data)`   | Lista recursos (options: limit, offset). |
| `GetAsset`       | `assetId, cb`                 | `(err, asset)`  | Obtiene un recurso por ID.           |
| `GetAssetUrl`    | `assetId, [expiresIn], cb`    | `(err, data)`   | Devuelve URL firmada (expiresIn en segundos). |
| `DeleteAsset`    | `assetId, cb`                 | `(err)`         | Elimina un recurso.                  |

## Subida de archivos (upload)

La subida de archivos desde FiveM requiere construir `multipart/form-data` y leer archivos del disco; este recurso no incluye un export de upload. Para subir desde el servidor puedes:

- Usar la API directamente con `PerformHttpRequest` y un body multipart, o
- Tener un servicio/backend que reciba el archivo y llame a la API de FiveHub (por ejemplo con el SDK de JavaScript).

## API de referencia

Se usan estos endpoints con las cabeceras:

- `X-API-KEY`: API Key (obligatoria).
- `X-Organization-Id`: ID de organización (opcional).

| Método | Ruta                  | Descripción                          |
|--------|------------------------|--------------------------------------|
| GET    | `/api/assets`          | Listar (query: `limit`, `offset`)   |
| GET    | `/api/assets/:id`      | Obtener uno                          |
| GET    | `/api/assets/:id/url`  | URL firmada (query: `expiresIn`)    |
| DELETE | `/api/assets/:id`      | Eliminar                             |

## Errores

En caso de error, el callback recibe como primer argumento un string (por ejemplo `"Invalid API key"`, `"Asset not found"`). Siempre comprueba `err` antes de usar el resultado.
