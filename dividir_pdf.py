#!/usr/bin/env python3
"""
Divide un PDF en varios archivos de N páginas cada uno.
Uso: python3 dividir_pdf.py archivo.pdf N
"""

import sys
import os


def split_pdf(pdf_path, pages_per_file):
    try:
        import fitz
    except ImportError:
        print("ERROR: Falta PyMuPDF. Ejecuta el instalador (instalar_dividir.sh).")
        sys.exit(1)

    doc = fitz.open(pdf_path)
    total = len(doc)

    if pages_per_file >= total:
        print(f"  Sin cambios — el PDF tiene {total} páginas y pediste dividir cada {pages_per_file}.")
        doc.close()
        return

    base, ext = os.path.splitext(pdf_path)
    num_files = (total + pages_per_file - 1) // pages_per_file
    digits = len(str(num_files))

    created = []
    for i in range(num_files):
        start = i * pages_per_file
        end = min(start + pages_per_file, total)

        out_doc = fitz.open()
        out_doc.insert_pdf(doc, from_page=start, to_page=end - 1)

        suffix = str(i + 1).zfill(digits)
        out_path = f"{base}_parte{suffix}{ext}"
        out_doc.save(out_path, garbage=4, deflate=True)
        out_doc.close()
        created.append(os.path.basename(out_path))

    doc.close()
    print(f"  ✓ {total} páginas divididas en {num_files} archivos ({pages_per_file} págs/archivo):")
    for name in created:
        print(f"    · {name}")


def main():
    if len(sys.argv) < 3:
        print("Uso: python3 dividir_pdf.py archivo.pdf N")
        sys.exit(1)

    pdf_path = sys.argv[1]
    try:
        pages_per_file = int(sys.argv[2])
        if pages_per_file < 1:
            raise ValueError
    except ValueError:
        print("ERROR: N debe ser un número entero positivo.")
        sys.exit(1)

    if not os.path.isfile(pdf_path):
        print(f"ERROR: No se encuentra el archivo: {pdf_path}")
        sys.exit(1)

    if not pdf_path.lower().endswith(".pdf"):
        print(f"ERROR: El archivo no es un PDF: {pdf_path}")
        sys.exit(1)

    print(f"Procesando: {os.path.basename(pdf_path)}")
    split_pdf(pdf_path, pages_per_file)


if __name__ == "__main__":
    main()
