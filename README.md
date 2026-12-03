# Mi Stock
Proyecto Flutter para Android con SQLite y acceso local. El código fuente está escrito, pero no se ha compilado ni probado en Flutter en el entorno de creación. La automatización compila y ejecuta pruebas en GitHub.

## Generar APK sin instalar programas
1. Entra a https://github.com/new y crea un repositorio privado llamado inventario-mariana. Activa Add a README file.
2. Descomprime el ZIP en tu equipo. En GitHub, abre el repositorio y pulsa Add file > Upload files. Arrastra los contenidos (lib, test, .github, pubspec.yaml, analysis_options.yaml y README.md), no el ZIP ni una carpeta padre. Confirma con Commit changes.
3. Comprueba que existe `.github/workflows/build-apk.yml` en la raíz. Si el navegador no subió la carpeta oculta, usa Add file > Create new file, escribe `.github/workflows/build-apk.yml` como nombre y pega el contenido del archivo del ZIP. Confirma.
4. Abre Actions > Generar APK Android. Si no se ejecutó automáticamente, Run workflow > Run workflow. Debes tener Actions habilitado en el repositorio.
5. Cuando el trabajo finalice correctamente, abre la ejecución y descarga Mi-Stock-APK en Artifacts. Descomprime y transfiere Mi-Stock.apk a Android. Instala solo si verificaste que es el APK que generaste desde tu repositorio. Android puede requerir autorización de instalación de esa fuente; no desactives Play Protect.

GitHub Actions requiere internet durante la compilación y está sujeto a las cuotas de tu cuenta. La app no requiere internet para funcionar. No se incluye un APK ya compilado. La firma por defecto de la plantilla Flutter es de prueba y puede cambiar entre ejecuciones; para distribuir actualizaciones sin perder datos, configura una firma release estable antes de usar la app con inventario real. No desinstales la app para actualizar sin respaldar los datos: se perdería el inventario.

## Desarrollo local opcional
Con Flutter estable y Android SDK instalados, genera una carpeta temporal con `flutter create --platforms=android --org cl.inventariomariana mi_stock`, reemplaza lib, test, pubspec.yaml y analysis_options.yaml por los de este ZIP, ejecuta `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --release`. La carpeta android se genera con la versión instalada y no se incluye preconstruida en el ZIP.

## Funcionalidades y decisiones
- Inicio de sesión en cada arranque en frío (no en cada regreso del fondo); cierre de sesión manual. Nombre exacto Mariana, sin distinguir mayúsculas. No equivale a una contraseña segura.
- SQLite local, cantidades de hasta tres decimales almacenadas como enteros escalados. Entradas y salidas atómicas, stock negativo prohibido. Stock inicial registrado como entrada.
- Edición de nombre, categoría, mínimo y notas; stock solo mediante movimientos. Unidad inmutable después de crear para evitar mezclar historiales. No incluye eliminación ni exportación/respaldo en esta versión.
- Historial por fecha local, todos los movimientos, resumen separado de kg y unidades; se conserva el nombre histórico.
- Sin inventario de ejemplo: inicia vacío. Los datos permanecen en el teléfono, pero borrar datos/desinstalar los elimina. No usar como único registro de negocio hasta validar en dispositivo y disponer de una estrategia de respaldo.
- Se incluyen pruebas unitarias de acceso, cantidades y alerta. Falta ejecutar pruebas de integración SQLite y validar en un dispositivo Android.

## Prueba manual sugerida
Rechazar otro nombre, acceder como Mariana, crear un queso con 2,5 kg y mínimo 1 kg, descontar 1,5 kg y comprobar alerta al llegar a 1 kg, intentar salida superior al stock y verificar rechazo, ingresar 0,5 kg, revisar historial y resumen, reiniciar app y comprobar persistencia y acceso. Cargar 50 productos y revisar desplazamiento y filtros.
