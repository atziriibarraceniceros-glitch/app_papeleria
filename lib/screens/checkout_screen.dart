import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/colors.dart';
import '../services/cart_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _metodoPago = 'Efectivo';
  bool _isProcessing = false;

  Future<void> _confirmarVenta() async {
    final cart = CartService.instance;
    if (cart.items.isEmpty) return;

    setState(() => _isProcessing = true);

    try {
      final client = Supabase.instance.client;
      final userId = client.auth.currentUser?.id;

      final ventaInsertada = await client
          .from('ventas')
          .insert({
            'usuario_id': userId,
            'total': double.parse(cart.total.toStringAsFixed(2)),
            'metodo_pago': _metodoPago,
            'fecha': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      final ventaId = ventaInsertada['id'];

      for (final item in cart.items) {
        await client.from('detalle_ventas').insert({
          'venta_id': ventaId,
          'producto_id': item.productoId,
          'cantidad': item.cantidad,
          'precio_unitario': item.precioUnitario,
        });

        final nuevoStock = (item.stockDisponible - item.cantidad).clamp(0, 999999);
        await client
            .from('productos')
            .update({'stock': nuevoStock})
            .eq('id', item.productoId);
      }

      cart.limpiar();

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al registrar la venta: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: PastelColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: PastelColors.textDark),
        title: const Text(
          'Procesar Pago',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: PastelColors.textDark,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFF8B7CF6).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.credit_card,
                size: 45,
                color: Color(0xFF8B7CF6),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Confirmar Pago',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: PastelColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Total a cobrar: \$${cart.total.toStringAsFixed(2)} (${cart.totalUnidades} arts.)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: PastelColors.lavenderPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: ['Efectivo', 'Tarjeta', 'Transferencia'].map((metodo) {
                final selected = _metodoPago == metodo;
                return ChoiceChip(
                  label: Text(metodo),
                  selected: selected,
                  selectedColor: PastelColors.lavenderLight,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selected
                        ? PastelColors.lavenderPrimary
                        : PastelColors.textMuted,
                  ),
                  onSelected: (_) => setState(() => _metodoPago = metodo),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B7CF6), Color(0xFFEC4899)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _confirmarVenta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.white,
                            size: 22,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Confirmar Pago',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _isProcessing ? null : () => Navigator.pop(context, false),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }
}