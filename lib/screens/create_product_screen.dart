import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/colors.dart';
import '../widgets/profile_drawer.dart';

class CreateProductScreen extends StatefulWidget {
  const CreateProductScreen({super.key});

  @override
  State<CreateProductScreen> createState() => _CreateProductScreenState();
}

class _CreateProductScreenState extends State<CreateProductScreen> {
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  final _categoriaController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  final List<String> _categoriasSugeridas = [
    'Escritura',
    'Arte',
    'Cuadernos',
    'Oficina',
    'Escolar',
  ];

  int _initialStock = 25;
  bool _isSaving = false;
  Uint8List? _imagenBytes;
  String _imagenExtension = 'jpg';

  Future<void> _seleccionarImagen(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final ext = pickedFile.name.split('.').last.toLowerCase();
        setState(() {
          _imagenBytes = bytes;
          _imagenExtension = (ext == 'png' || ext == 'jpg' || ext == 'jpeg' || ext == 'webp')
              ? ext
              : 'jpg';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo obtener la imagen: $e')),
        );
      }
    }
  }

  Future<String?> _subirImagenASupabase() async {
    if (_imagenBytes == null) return null;

    final fileName =
        'prod_${DateTime.now().millisecondsSinceEpoch}.$_imagenExtension';
    final contentType = _imagenExtension == 'png'
        ? 'image/png'
        : _imagenExtension == 'webp'
            ? 'image/webp'
            : 'image/jpeg';

    await Supabase.instance.client.storage
        .from('productos')
        .uploadBinary(
          fileName,
          _imagenBytes!,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );

    return Supabase.instance.client.storage
        .from('productos')
        .getPublicUrl(fileName);
  }

  Future<void> _guardarProducto() async {
    final nombre = _nombreController.text.trim();
    final descripcion = _descripcionController.text.trim();
    final categoria = _categoriaController.text.trim();
    final precioText = _precioController.text.trim().replaceAll(',', '.');
    final precio = double.tryParse(precioText);

    if (nombre.isEmpty || categoria.isEmpty || precio == null || precio < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa nombre, categoría y un precio válido'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final imagenUrl = await _subirImagenASupabase();

      final payload = <String, dynamic>{
        'nombre': nombre,
        'descripcion': descripcion,
        'precio': precio,
        'stock': _initialStock,
        'categoria': categoria,
      };
      if (imagenUrl != null) {
        payload['imagen_url'] = imagenUrl;
      }

      await Supabase.instance.client.from('productos').insert(payload);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Producto registrado con éxito!')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar producto: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _precioController.dispose();
    _categoriaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PastelColors.background,
      endDrawer: const ProfileDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: PastelColors.textDark),
        title: const Text(
          'Registrar Nuevo Producto',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: PastelColors.textDark,
          ),
        ),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.person, color: PastelColors.lavenderPrimary),
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PastelColors.lavenderLight, width: 2),
              ),
              child: Column(
                children: [
                  if (_imagenBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        _imagenBytes!,
                        height: 140,
                        width: 140,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => setState(() => _imagenBytes = null),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Quitar imagen'),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 40,
                      color: PastelColors.lavenderPrimary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Subir imagen del producto',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: PastelColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'PNG o JPG hasta 5MB. Fondo claro recomendado.',
                      style: TextStyle(fontSize: 12, color: PastelColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _seleccionarImagen(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 16),
                        label: const Text('Tomar Foto'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => _seleccionarImagen(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined, size: 16),
                        label: const Text('Galería'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInputCard(
              controller: _nombreController,
              label: 'Nombre del producto *',
              hint: 'Ej. Cuaderno Profesional Raya 100 Hojas',
            ),
            const SizedBox(height: 12),
            _buildInputCard(
              controller: _descripcionController,
              label: 'Descripción',
              hint: 'Ej. Pasta dura 100 hojas cuadro chico',
            ),
            const SizedBox(height: 12),
            _buildInputCard(
              controller: _precioController,
              label: 'Precio de venta *',
              hint: 'Ej. 45.00',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Categoría *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: PastelColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _categoriaController,
                    decoration: InputDecoration(
                      hintText: 'Escribe o elige una categoría...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: PastelColors.textMuted,
                      ),
                      filled: true,
                      fillColor: PastelColors.surfaceSubtle,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _categoriasSugeridas.map((cat) {
                      return ActionChip(
                        label: Text(
                          cat,
                          style: const TextStyle(
                            fontSize: 12,
                            color: PastelColors.lavenderPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: PastelColors.lavenderLight,
                        side: BorderSide.none,
                        onPressed: () {
                          setState(() => _categoriaController.text = cat);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stock inicial',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: PastelColors.textDark,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: PastelColors.lavenderPrimary,
                        ),
                        onPressed: () => setState(
                          () => _initialStock =
                              (_initialStock > 0) ? _initialStock - 1 : 0,
                        ),
                      ),
                      Text(
                        '$_initialStock',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: PastelColors.lavenderPrimary,
                        ),
                        onPressed: () => setState(() => _initialStock++),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _guardarProducto,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.check, color: Colors.white),
              label: Text(
                _isSaving ? 'Guardando...' : 'Agregar producto',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: PastelColors.lavenderPrimary,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: PastelColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: PastelColors.textMuted,
              ),
              filled: true,
              fillColor: PastelColors.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}