
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const GoldAIPro());
}

class GoldAIPro extends StatelessWidget {
  const GoldAIPro({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gold AI Pro (Abo dolf)',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
        ),
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  double? goldPrice;
  String marketStatus = 'CONNECTING...';
  String lastUpdate = 'Not updated yet';
  String errorMessage = '';
  Timer? refreshTimer;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchGoldPrice();
    refreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => fetchGoldPrice(),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchGoldPrice() async {
    if (loading) return;
    loading = true;

    try {
      final response = await http
          .get(Uri.parse('https://xaus.com/api/v1/spot'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final price = (data['spot_usd_oz'] as num).toDouble();

      final updated = data['updated_at']?.toString() ?? '';
      final state = data['data_state'];
      final status = state is Map
          ? state['status']?.toString() ?? 'unknown'
          : 'unknown';

      if (!mounted) return;

      setState(() {
        goldPrice = price;
        marketStatus =
            status == 'fresh' ? 'PRICE UPDATED' : 'LAST AVAILABLE PRICE';
        lastUpdate = updated.isNotEmpty ? updated : 'Time unavailable';
        errorMessage = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        marketStatus = 'CONNECTION ERROR';
        errorMessage = 'Could not load gold price. Check internet.';
      });
    } finally {
      loading = false;
      if (mounted) setState(() {});
    }
  }

  Widget infoCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF171D28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD4AF37)),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF11151D),
        centerTitle: true,
        title: const Text(
          'Gold AI Pro',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),
            const Icon(
              Icons.pets,
              color: Color(0xFFD4AF37),
              size: 75,
            ),
            const Text(
              '(Abo dolf)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'XAUUSD - GOLD',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'AI GOLD MARKET ANALYSIS',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            infoCard(
              'MARKET STATUS',
              marketStatus,
              const Color(0xFFD4AF37),
            ),
            infoCard(
              'GOLD PRICE (USD / OUNCE)',
              goldPrice == null
                  ? 'Waiting for data...'
                  : '\$${goldPrice!.toStringAsFixed(2)}',
              Colors.white,
            ),
            infoCard(
              'LAST UPDATE',
              lastUpdate,
              Colors.white,
            ),
            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ElevatedButton.icon(
              onPressed: loading ? null : fetchGoldPrice,
              icon: const Icon(Icons.refresh),
              label: Text(loading ? 'UPDATING...' : 'UPDATE GOLD PRICE'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(15),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'TRADING SIGNALS',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD4AF37),
              ),
            ),
            const SizedBox(height: 12),
            infoCard('BUY', 'Awaiting technical analysis', Colors.green),
            infoCard('SELL', 'Awaiting technical analysis', Colors.red),
            infoCard(
              'AI ANALYSIS',
              'AI engine not connected yet',
              Colors.blueGrey,
            ),
            const SizedBox(height: 15),
            const Text(
              'Gold price data: xaus.com',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 15),
            const Text(
              'Developed by Abo dolf',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
