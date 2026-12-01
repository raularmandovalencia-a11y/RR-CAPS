# RR Caps · Panel Admin

Panel de administración de RR Caps hecho en Flutter Web + Supabase.

## Preparar Supabase (una sola vez)

En Supabase → SQL Editor, ejecutar [supabase/fotos_multiples.sql](supabase/fotos_multiples.sql).
Crea la columna `imagenes` y el bucket público `productos` para las fotos.
La columna `imagen1` se sigue llenando con la portada, así que la tienda pública no cambia.

## Correr en local

```
flutter pub get
flutter run -d chrome
```

## Publicar en la nube: https://admin.rrcaps.store

La tienda sigue en `rrcaps.store` (Netlify). El panel se publica con GitHub Pages en el subdominio `admin`.

Configuración (una sola vez):

1. GitHub → repo `RR-CAPS` → Settings → Pages → Source: **GitHub Actions**.
2. En la misma página, Custom domain: `admin.rrcaps.store` y activar **Enforce HTTPS** cuando aparezca.
3. Namecheap → rrcaps.store → Advanced DNS → agregar registro:
   - Tipo `CNAME`, Host `admin`, Valor `raularmandovalencia-a11y.github.io.`

Después, cada push a `main` ejecuta [.github/workflows/deploy.yml](.github/workflows/deploy.yml): corre los tests, compila y publica.
