import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/cart_service.dart';
import '../widgets/profile_drawer.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = CartService.instance;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        final items = _cart.items;
        final subtotal = _cart.subtotal;
        final iva = _cart.iva;
        final total = _cart.total;

        return Scaffold(
          backgroundColor: PastelColors.background,
          endDrawer: const ProfileDrawer(),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text(
              'Carrito de Compras',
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
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: PastelColors.mintLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.local_shipping_outlined, color: PastelColors.mintSuccess),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'ENVÍO LOCAL GRATUITO en compras mayores a \$250',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: PastelColors.mintSuccess,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: PastelColors.lavenderLight,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 40,
                            color: PastelColors.lavenderPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'El carrito está vacío',
                          style: TextStyle(
                            fontSize: 16,
                            color: PastelColors.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Agrega productos desde la pestaña de Inventario.',
                          style: TextStyle(
                            fontSize: 13,
                            color: PastelColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...items.map((item) => _buildCartItem(item)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _buildSummaryRow('IVA (16%)', '\$${iva.toStringAsFixed(2)}'),
                      const Divider(height: 24),
                      _buildSummaryRow(
                        'Total a Pagar',
                        '\$${total.toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: items.isEmpty
                          ? [Colors.grey.shade400, Colors.grey.shade400]
                          : const [Color(0xFF8B7CF6), Color(0xFFEC4899)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: ElevatedButton(
                    onPressed: items.isEmpty
                        ? null
                        : () async {
                            final pagado = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CheckoutScreen(),
                              ),
                            );
                            if (pagado == true && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('¡Venta registrada en Supabase y stock actualizado!'),
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline, color: Colors.white, size: 20),
                        SizedBox(width: 10),
                        Text(
                          'Procesar Pago',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCartItem(CartItem item) {
    final imagen = item.imagen;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PastelColors.lavenderLight,
                  borderRadius: BorderRadius.circular(12),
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
                                  width: 16,
                                  height: 16,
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
                    if (item.categoria.isNotEmpty)
                      Text(
                        item.categoria.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: PastelColors.lavenderPrimary,
                        ),
                      ),
                    Text(
                      item.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: PastelColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${item.precioUnitario.toStringAsFixed(2)} c/u  •  Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PastelColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: PastelColors.lavenderPrimary,
                      size: 22,
                    ),
                    onPressed: () => _cart.decrementar(item.productoId),
                  ),
                  Text(
                    '${item.cantidad}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: PastelColors.lavenderPrimary,
                      size: 22,
                    ),
                    onPressed: () => _cart.incrementar(item.productoId),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => _cart.eliminar(item.productoId),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: PastelColors.coralDanger,
                ),
                label: const Text(
                  'Eliminar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: PastelColors.coralDanger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? textColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? PastelColors.textDark : PastelColors.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 13,
            fontWeight: FontWeight.bold,
            color: textColor ??
                (isTotal ? PastelColors.lavenderPrimary : PastelColors.textDark),
          ),
        ),
      ],
    );
  }
}