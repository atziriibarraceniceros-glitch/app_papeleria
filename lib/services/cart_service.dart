import 'package:flutter/foundation.dart';

class CartItem {
  final int productoId;
  final String nombre;
  final String categoria;
  final double precioUnitario;
  final int stockDisponible;
  // Nota: Campo opcional agregado para conservar la ruta o URL de la imagen del producto.
  final String imagen;
  int cantidad;

  CartItem({
    required this.productoId,
    required this.nombre,
    required this.categoria,
    required this.precioUnitario,
    required this.stockDisponible,
    this.imagen = '',
    this.cantidad = 1,
  });

  double get subtotal => precioUnitario * cantidad;
}

class CartService extends ChangeNotifier {
  CartService._();
  static final CartService instance = CartService._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalUnidades =>
      _items.fold(0, (sum, item) => sum + item.cantidad);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get iva => subtotal * 0.16;

  double get total => subtotal + iva;

  String agregarProducto(dynamic producto) {
    final int id = producto['id'] is int
        ? producto['id']
        : int.tryParse(producto['id'].toString()) ?? 0;
    final String nombre = (producto['nombre'] ?? 'Producto').toString();
    final String categoria = (producto['categoria'] ?? '').toString();
    // Nota: Lee 'imagen_url' o 'imagen' del mapa del producto si viene disponible.
    final String imagen =
        (producto['imagen_url'] ?? producto['imagen'] ?? '').toString();
    final double precio = producto['precio'] is num
        ? (producto['precio'] as num).toDouble()
        : double.tryParse(producto['precio'].toString()) ?? 0.0;
    final int stock = producto['stock'] is int
        ? producto['stock']
        : int.tryParse(producto['stock'].toString()) ?? 0;

    if (stock <= 0) {
      return 'Producto agotado';
    }

    final index = _items.indexWhere((e) => e.productoId == id);
    if (index != -1) {
      if (_items[index].cantidad >= stock) {
        return 'Stock máximo alcanzado ($stock disp.)';
      }
      _items[index].cantidad++;
    } else {
      _items.add(
        CartItem(
          productoId: id,
          nombre: nombre,
          categoria: categoria,
          precioUnitario: precio,
          stockDisponible: stock,
          imagen: imagen,
          cantidad: 1,
        ),
      );
    }

    notifyListeners();
    return 'Agregado: $nombre';
  }

  void incrementar(int productoId) {
    final index = _items.indexWhere((e) => e.productoId == productoId);
    if (index != -1 && _items[index].cantidad < _items[index].stockDisponible) {
      _items[index].cantidad++;
      notifyListeners();
    }
  }

  void decrementar(int productoId) {
    final index = _items.indexWhere((e) => e.productoId == productoId);
    if (index != -1) {
      if (_items[index].cantidad > 1) {
        _items[index].cantidad--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void eliminar(int productoId) {
    _items.removeWhere((e) => e.productoId == productoId);
    notifyListeners();
  }

  void limpiar() {
    _items.clear();
    notifyListeners();
  }
}