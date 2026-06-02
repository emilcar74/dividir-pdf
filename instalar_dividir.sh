#!/bin/bash
set -e

ACTION_NAME="PDF - Dividir documento"
SCRIPT_NAME="dividir_pdf.py"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_DIR="$SERVICES_DIR/${ACTION_NAME}.workflow"
SCRIPT_DEST="$HOME/.local/bin/$SCRIPT_NAME"

echo "=================================================="
echo "  Instalador: $ACTION_NAME"
echo "=================================================="
echo ""

echo "▶ Comprobando Python 3..."
PYTHON=/usr/bin/python3
if [ ! -x "$PYTHON" ]; then
    echo "  ERROR: No se encuentra $PYTHON"
    exit 1
fi
echo "  OK: $($PYTHON --version)"

echo ""
echo "▶ Comprobando PyMuPDF..."
if $PYTHON -c "import fitz" &>/dev/null; then
    echo "  Ya instalado."
else
    $PYTHON -m pip install --quiet pymupdf
    echo "  OK: PyMuPDF instalado."
fi

echo ""
echo "▶ Copiando script a $SCRIPT_DEST..."
mkdir -p "$HOME/.local/bin"
SCRIPT_SRC="$(dirname "$0")/$SCRIPT_NAME"
if [ ! -f "$SCRIPT_SRC" ]; then
    echo "  ERROR: No encuentro $SCRIPT_NAME junto a este instalador."
    exit 1
fi
cp "$SCRIPT_SRC" "$SCRIPT_DEST"
chmod +x "$SCRIPT_DEST"
echo "  OK"

echo ""
echo "▶ Creando Acción Rápida..."
mkdir -p "$SERVICES_DIR"
[ -d "$WORKFLOW_DIR" ] && rm -rf "$WORKFLOW_DIR"
mkdir -p "$WORKFLOW_DIR/Contents"

$PYTHON - "$WORKFLOW_DIR/Contents/document.wflow" "$SCRIPT_DEST" "$ACTION_NAME" << 'PYEOF'
import sys

out_path = sys.argv[1]
script_path = sys.argv[2]
action_name = sys.argv[3]

command = (
    "while IFS= read -r f; do\n"
    "    result=$(osascript -e 'display dialog \"¿Cada cuántas páginas dividir el PDF?\" default answer \"1\" with title \"PDF - Dividir documento\" buttons {\"Cancelar\", \"Dividir\"} default button \"Dividir\"')\n"
    "    if [ $? -ne 0 ]; then exit 0; fi\n"
    "    n=$(echo \"$result\" | sed 's/.*text returned://')\n"
    "    /usr/bin/python3 \"" + script_path + "\" \"$f\" \"$n\"\n"
    "done"
)

xml = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>AMApplicationBuild</key><string>521.1</string>
    <key>AMApplicationVersion</key><string>2.10</string>
    <key>AMDocumentVersion</key><string>2</string>
    <key>actions</key>
    <array>
        <dict>
            <key>action</key>
            <dict>
                <key>AMAccepts</key>
                <dict>
                    <key>Container</key><string>List</string>
                    <key>Optional</key><true/>
                    <key>Types</key><array><string>com.adobe.pdf</string></array>
                </dict>
                <key>AMActionVersion</key><string>2.0.3</string>
                <key>AMApplication</key><array><string>Finder</string></array>
                <key>AMParameterProperties</key>
                <dict>
                    <key>COMMAND_STRING</key><dict/>
                    <key>shell</key><dict/>
                    <key>source</key><dict/>
                </dict>
                <key>AMProvides</key>
                <dict>
                    <key>Container</key><string>List</string>
                    <key>Types</key><array><string>com.adobe.pdf</string></array>
                </dict>
                <key>ActionBundlePath</key><string>/System/Library/Automator/Run Shell Script.action</string>
                <key>ActionName</key><string>Run Shell Script</string>
                <key>ActionParameters</key>
                <dict>
                    <key>COMMAND_STRING</key><string>""" + command + """</string>
                    <key>shell</key><string>/bin/bash</string>
                    <key>source</key><string>pass input to stdin</string>
                </dict>
                <key>BundleIdentifier</key><string>com.apple.RunShellScript</string>
                <key>CFBundleVersion</key><string>2.0.3</string>
                <key>CanShowSelectedItemsWhenRun</key><false/>
                <key>CanShowWhenRun</key><true/>
                <key>Category</key><array><string>AMCategoryUtilities</string></array>
                <key>Class Name</key><string>RunShellScriptAction</string>
                <key>InputUUID</key><string>A1B2C3D4-1111-2222-3333-000000000001</string>
                <key>Keywords</key><array><string>Shell</string></array>
                <key>OutputUUID</key><string>A1B2C3D4-1111-2222-3333-000000000002</string>
                <key>UUID</key><string>A1B2C3D4-1111-2222-3333-000000000003</string>
                <key>UnlockTimeout</key><integer>0</integer>
                <key>arguments</key><dict/>
                <key>isViewVisible</key><integer>1</integer>
                <key>location</key><string>309.000000:253.000000</string>
                <key>nibPath</key><string>/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib</string>
            </dict>
            <key>isViewVisible</key><integer>1</integer>
        </dict>
    </array>
    <key>connectors</key><dict/>
    <key>workflowMetaData</key>
    <dict>
        <key>applicationBundleIDsByPath</key><dict/>
        <key>applicationPaths</key><array/>
        <key>inputTypeIdentifier</key><string>com.apple.Automator.fileSystemObject</string>
        <key>outputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
        <key>presentationMode</key><integer>11</integer>
        <key>processesInput</key><integer>1</integer>
        <key>serviceInputTypeIdentifier</key><string>com.apple.Automator.fileSystemObject</string>
        <key>serviceOutputTypeIdentifier</key><string>com.apple.Automator.nothing</string>
        <key>serviceProcessesInput</key><integer>1</integer>
        <key>systemImageName</key><string>NSActionTemplate</string>
        <key>useAutomaticInputType</key><integer>0</integer>
        <key>workflowTypeIdentifier</key><string>com.apple.Automator.servicesMenu</string>
    </dict>
</dict>
</plist>"""

with open(out_path, "w", encoding="utf-8") as f:
    f.write(xml)
print("  Workflow XML escrito correctamente.")
PYEOF

$PYTHON - "$WORKFLOW_DIR/Contents/Info.plist" "$ACTION_NAME" << 'PYEOF'
import sys

out_path = sys.argv[1]
action_name = sys.argv[2]

xml = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSServices</key>
    <array>
        <dict>
            <key>NSMenuItem</key>
            <dict>
                <key>default</key>
                <string>""" + action_name + """</string>
            </dict>
            <key>NSMessage</key><string>runWorkflowAsService</string>
            <key>NSRequiredContext</key>
            <dict>
                <key>NSApplicationIdentifier</key><string>com.apple.finder</string>
            </dict>
            <key>NSSendFileTypes</key>
            <array><string>com.adobe.pdf</string></array>
        </dict>
    </array>
</dict>
</plist>"""

with open(out_path, "w", encoding="utf-8") as f:
    f.write(xml)
PYEOF

echo "  OK: Workflow creado en $WORKFLOW_DIR"

echo ""
echo "▶ Registrando el servicio..."
/System/Library/CoreServices/pbs -update 2>/dev/null || true

echo ""
echo "=================================================="
echo "  ✅ Instalación completada"
echo "=================================================="
echo ""
echo "  Clic derecho sobre un PDF → Acciones Rápidas → «$ACTION_NAME»"
echo "  Si no aparece, cierra Finder (Cmd+Q) y vuelve a abrirlo."
echo ""
