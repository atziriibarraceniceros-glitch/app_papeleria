import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/colors.dart';
import '../services/cart_service.dart';
import '../widgets/profile_drawer.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final bool _isAdmin = true;
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> _productos = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await Supabase.instance.client
          .from('productos')
          .select()
          .order('id', ascending: true);

      if (mounted) {
        setState(() {
          _productos = List<dynamic>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar inventario: $e';
          _isLoading = false;
        });
      }
    }
  }

  List<dynamic> get _productosFiltrados {
    if (_searchQuery.isEmpty) return _productos;
    final query = _searchQuery.toLowerCase();
    return _productos.where((p) {
      final nombre = (p['nombre'] ?? '').toString().toLowerCase();
      final descripcion = (p['descripcion'] ?? '').toString().toLowerCase();
      final categoria = (p['categoria'] ?? '').toString().toLowerCase();
      return nombre.contains(query) ||
          descripcion.contains(query) ||
          categoria.contains(query);
    }).toList();
  }

  int _leerStock(dynamic p) {
    final val = p['stock'] ?? 0;
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? 0;
  }

  double _leerPrecio(dynamic p) {
    final val = p['precio'] ?? 0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0.0;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int totalCatalogo = _productos.length;
    double valorTotal = 0;
    int bajoStock = 0;
    int agotados = 0;

    for (final p in _productos) {
      final stock = _leerStock(p);
      final precio = _leerPrecio(p);

      valorTotal += stock * precio;
      if (stock <= 0) {
        agotados++;
      } else if (stock <= 15) {
        bajoStock++;
      }
    }

    final filtrados = _productosFiltrados;

    return Scaffold(
      backgroundColor: PastelColors.background,
      endDrawer: const ProfileDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PAPELNOVA',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: PastelColors.lavenderPrimary,
              ),
            ),
            Text(
              'Inventario',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PastelColors.textDark,
              ),
            ),
          ],
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                color: PastelColors.lavenderPrimary,
              ),
              tooltip: 'Agregar Producto',
              onPressed: () async {
                await Navigator.pushNamed(context, '/create_product');
                _cargarProductos();
              },
            ),
          Builder(
            builder: (ctx) => InkWell(
              onTap: () => Scaffold.of(ctx).openEndDrawer(),
              child: const Padding(
                padding: EdgeInsets.only(right: 16, left: 4),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: PastelColors.lavenderLight,
                  child: Icon(
                    Icons.person,
                    size: 20,
                    color: PastelColors.lavenderPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargarProductos,
        color: PastelColors.lavenderPrimary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      'TOTAL CATÁLOGO',
                      '$totalCatalogo',
                      'Productos activos',
                      PastelColors.lavenderLight,
                      PastelColors.lavenderPrimary,
                      Icons.inventory_2_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKpiCard(
                      'VALOR TOTAL',
                      '\$${valorTotal.toStringAsFixed(2)}',
                      'En stock tienda',
                      PastelColors.mintLight,
                      PastelColors.mintSuccess,
                      Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildKpiCard(
                      'BAJO STOCK',
                      '$bajoStock',
                      'Revisar (≤ 15)',
                      PastelColors.peachLight,
                      PastelColors.peachWarning,
                      Icons.warning_amber_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKpiCard(
                      'AGOTADOS',
                      '$agotados',
                      'Crítico',
                      PastelColors.coralLight,
                      PastelColors.coralDanger,
                      Icons.remove_shopping_cart_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Buscar por producto, categoría o descripción...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: PastelColors.textMuted,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: CircularProgressIndicator(
                      color: PastelColors.lavenderPrimary,
                    ),
                  ),
                )
              else if (_errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off, size: 48, color: PastelColors.coralDanger),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: PastelColors.textMuted),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _cargarProductos,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_productos.isEmpty)
                _buildEmptyState()
              else if (filtrados.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'No se encontraron productos con esa búsqueda.',
                      style: TextStyle(color: PastelColors.textMuted),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtrados.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _buildProductCard(filtrados[index]);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic producto) {
    final nombre = (producto['nombre'] ?? 'Sin nombre').toString();
    final descripcion = (producto['descripcion'] ?? '').toString();
    final categoria = (producto['categoria'] ?? '').toString();
    final imagen = (producto['imagen_url'] ?? producto['imagen'] ?? '').toString();
    final stock = _leerStock(producto);
    final precio = _leerPrecio(producto);

    Color badgeBg = PastelColors.mintLight;
    Color badgeText = PastelColors.mintSuccess;
    String badgeLabel = '$stock disp.';

    if (stock <= 0) {
      badgeBg = PastelColors.coralLight;
      badgeText = PastelColors.coralDanger;
      badgeLabel = 'Agotado';
    } else if (stock <= 15) {
      badgeBg = PastelColors.peachLight;
      badgeText = PastelColors.peachWarning;
      badgeLabel = 'Bajo: $stock';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: PastelColors.lavenderLight,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: imagen.startsWith('http://') || imagen.startsWith('https://')
                ? Image.network(
                    imagen,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PastelColors.lavenderPrimary,
                              ),
                            ),
                          ),
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.inventory_2_outlined,
                      color: PastelColors.lavenderPrimary,
                    ),
                  )
                : imagen.startsWith('assets/')
                    ? Image.asset(
                        imagen,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.inventory_2_outlined,
                          color: PastelColors.lavenderPrimary,
                        ),
                      )
                    : const Icon(
                        Icons.inventory_2_outlined,
                        color: PastelColors.lavenderPrimary,
                      ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (categoria.isNotEmpty)
                  Text(
                    categoria.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: PastelColors.lavenderPrimary,
                    ),
                  ),
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: PastelColors.textDark,
                  ),
                ),
                if (descripcion.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    descripcion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: PastelColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${precio.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: PastelColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Agregar al carrito',
            onPressed: stock <= 0
                ? null
                : () {
                    final msg = CartService.instance.agregarProducto(producto);
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(msg),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
            style: IconButton.styleFrom(
              backgroundColor: stock <= 0
                  ? PastelColors.surfaceSubtle
                  : PastelColors.lavenderLight,
              foregroundColor: PastelColors.lavenderPrimary,
            ),
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: PastelColors.lavenderLight,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 48,
                color: PastelColors.lavenderPrimary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Inventario vacío',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: PastelColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Aún no hay productos registrados en Supabase.\nPresiona el botón para agregar el primero.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: PastelColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            if (_isAdmin)
              ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/create_product');
                  _cargarProductos();
                },
                icon: const Icon(Icons.add),
                label: const Text('Agregar producto'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PastelColors.lavenderPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(
    String label,
    String value,
    String subtext,
    Color bg,
    Color iconColor,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ),
              Icon(
                icon,
                size: 18,
                color: iconColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtext,
            style: TextStyle(
              fontSize: 11,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}