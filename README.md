# PDF - Dividir documento — Acción Rápida para macOS

Acción Rápida para Finder que divide un PDF en varios archivos indicando cada cuántas páginas hacer el corte. Un diálogo nativo de macOS te pregunta el número antes de procesar. El archivo original no se modifica.

---

## Requisitos

- macOS 12 Monterey o superior
- Python 3 en `/usr/bin/python3` (incluido en cualquier Mac moderno)

Si recibes un error indicando que Python no está disponible, instala las Command Line Tools de Xcode:

```bash
xcode-select --install
```

---

## Instalación

1. Descarga `dividir_pdf.py` e `instalar_dividir.sh` en la **misma carpeta**.

2. Abre Terminal (`Cmd + Espacio` → "Terminal" → Enter).

3. Navega a esa carpeta:

   ```bash
   cd ~/Desktop
   ```

4. Da permisos de ejecución al instalador:

   ```bash
   chmod +x instalar_dividir.sh
   ```

5. Ejecútalo:

   ```bash
   ./instalar_dividir.sh
   ```

   El instalador instala la librería necesaria (PyMuPDF), copia el script a `~/.local/bin/` y crea la Acción Rápida en el sistema.

6. Si la acción no aparece en Finder de inmediato, ciérralo con `Cmd + Q` y vuelve a abrirlo.

---

## Uso

1. Selecciona un PDF en Finder.
2. Clic derecho → **Acciones Rápidas** → **PDF - Dividir documento**.
3. Escribe el número de páginas por archivo en el diálogo que aparece y pulsa **Dividir**.
4. Los archivos resultantes se guardan junto al original con el sufijo `_parte01`, `_parte02`, etc.

**Ejemplo:** un PDF de 12 páginas dividido cada 4 genera:
```
documento_parte01.pdf  (páginas 1–4)
documento_parte02.pdf  (páginas 5–8)
documento_parte03.pdf  (páginas 9–12)
```

---

## Cómo funciona

El script usa [PyMuPDF](https://pymupdf.readthedocs.io/) para extraer los rangos de páginas indicados y guardar cada fragmento como un PDF independiente. El número de dígitos en el sufijo se ajusta automáticamente al total de partes generadas.

---

## Desinstalación

```bash
rm -rf ~/Library/Services/PDF\ -\ Dividir\ documento.workflow
rm ~/.local/bin/dividir_pdf.py
```

---

## Licencia

MIT
