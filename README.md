# Mi Stock — versión 1.2.0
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
- Edición de nombre, categoría, mínimo y notas; stock solo mediante movimientos. Unidad editable únicamente antes del primer movimiento y con stock cero, para evitar mezclar historiales. No incluye eliminación ni exportación/respaldo en esta versión.
- Historial por fecha local, todos los movimientos, resumen separado de kg y unidades; se conserva el nombre histórico.
- Catálogo inicial de 34 productos: Agrosuper (13), San Jorge (7), Quesos y lácteos (7) y La Reina (7). Stock y mínimos iniciales en cero; sin movimientos ficticios. Los datos permanecen en el teléfono, pero borrar datos/desinstalar los elimina. No usar como único registro de negocio hasta validar en dispositivo y disponer de una estrategia de respaldo.
- Se incluyen pruebas unitarias de acceso, cantidades y alerta. Se agregan pruebas del catálogo. Falta ejecutar las pruebas Flutter y validar la actualización en un dispositivo Android.

## Prueba manual sugerida
Rechazar otro nombre, acceder como Mariana, crear un queso con 2,5 kg y mínimo 1 kg, descontar 1,5 kg y comprobar alerta al llegar a 1 kg, intentar salida superior al stock y verificar rechazo, ingresar 0,5 kg, revisar historial y resumen, reiniciar app y comprobar persistencia y acceso. Cargar 50 productos y revisar desplazamiento y filtros.


## Actualizar el repositorio existente
- No crees otro repositorio. Descomprime este ZIP y abre la carpeta que contiene lib, test y pubspec.yaml.
- En Code > Add file > Upload files, arrastra lib, test, pubspec.yaml y README.md. Conserva assets y el workflow existente. Confirma los cambios en main. Actions compilará la versión 1.2.0+3.
- Si ya usas la versión anterior con datos reales, NO la desinstales. La nueva base de datos conserva ID, cantidades y movimientos al migrar de v1 a v2 si Android permite instalarla como actualización. Los APK de prueba de ejecuciones distintas pueden tener firmas diferentes: si Android rechaza la actualización por firma, detente. Esta versión no incluye exportación ni respaldo. Conserva la app anterior y los datos; no borres nada.
- La migración agrega proveedor a productos y movimientos, asigna el proveedor a coincidencias únicas de nombre normalizado y solo crea los nombres que faltan. Los movimientos antiguos quedan como Sin proveedor; los nuevos guardan el proveedor histórico. La migración no inventa movimientos ni cambia las cantidades existentes.
- La unidad inicial supuesta es kg para los productos salvo Salchichas (5 unidades), contabilizada como paquetes (unidad). Salchichas (1 kg) se mide en kg. Revisa las unidades antes del primer movimiento. Todos los mínimos nuevos son cero, por lo que los productos sin stock se muestran en rojo. Quesos y lácteos es un grupo, no un proveedor confirmado.

## Bienvenida personalizada (1.2)
- Tras cada acceso autorizado, se muestra una frase durante 10 segundos, con una X para cerrarla de inmediato. No vuelve a aparecer por regresar del fondo durante una sesión abierta.
- Se recorren 20 frases en orden, empezando por la solicitada. El índice se conserva en un archivo local independiente; al completar las 20, vuelve a la primera. Si falla la escritura de la preferencia, el inventario sigue disponible.
- No se modifica el esquema SQLite ni el catálogo. Se mantiene la misma advertencia sobre firmas de APK y respaldo de datos de la versión anterior.
- Prueba: rechazar otro nombre, ingresar Mariana, comprobar la frase y el cierre a los 10 segundos; cerrar sesión y entrar nuevamente para verificar la siguiente frase y cerrar con X.
