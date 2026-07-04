import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/app_drawer.dart';

class SubscribeScreen extends StatefulWidget {
  const SubscribeScreen({Key? key}) : super(key: key);

  @override
  State<SubscribeScreen> createState() => _SubscribeScreenState();
}

class _SubscribeScreenState extends State<SubscribeScreen> {
  bool _isAnnual = false;
  bool _isProcessing = false;

  void _handlePayment() async {
    setState(() {
      _isProcessing = true;
    });

    // Simulating Secure Payment gateway verification loop (like Razorpay verify signature flow)
    await Future.delayed(const Duration(seconds: 2));

    await AuthService.upgradeToPro();

    if (mounted) {
      setState(() {
        _isProcessing = false;
      });

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Payment Success!'),
            ],
          ),
          content: const Text(
            'Thank you for upgrading to TaniOS AI Pro! Your unlimited doubts and priority model features are now active.',
          ),
          actions: [
            TextButton(
              child: const Text('Back to Dashboard'),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacementNamed('/dashboard');
              },
            )
          ],
        ),
      );
    }
  }

  Widget _buildCheckRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          const Icon(Icons.check, color: Color(0xFF6366F1), size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade to Pro', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Pricing header
            const Icon(Icons.auto_awesome, size: 48, color: Colors.amber),
            const SizedBox(height: 8),
            const Text(
              'Unlock TaniOS AI Pro',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Supercharge your exam preparation with unlimited queries.',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Plan period switcher
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Monthly', style: TextStyle(fontWeight: FontWeight.w500)),
                Switch(
                  value: _isAnnual,
                  onChanged: (val) {
                    setState(() => _isAnnual = val);
                  },
                  activeColor: const Color(0xFF6366F1),
                ),
                Row(
                  children: [
                    const Text('Annual', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'SAVE 50%',
                        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Subscription Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isAnnual ? 'Annual Pass' : 'Monthly Premium',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Best Value',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6366F1)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    textBaseline: TextBaseline.alphabetic,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    children: [
                      Text(
                        _isAnnual ? '₹999' : '₹199',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _isAnnual ? ' / year' : ' / month',
                        style: const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  
                  // Features Checklist
                  _buildCheckRow('Unlimited doubt solving queries'),
                  _buildCheckRow('Zero daily rate limits & cold starts'),
                  _buildCheckRow('Priority Gemini 1.5 Pro model access'),
                  _buildCheckRow('CBSE & State Board question alignment'),
                  _buildCheckRow('Export generated notes to PDF (Coming soon)'),
                  
                  const SizedBox(height: 28),

                  // Upgrade Button
                  if (user?.isPro == true)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: null,
                      child: const Text('PRO Active on this Account', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70)),
                    )
                  else if (_isProcessing)
                    const Center(child: CircularProgressIndicator())
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handlePayment,
                      child: const Text('Upgrade & Checkout Now', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
