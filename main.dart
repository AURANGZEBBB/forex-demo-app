import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ForexDemoApp());

class ForexDemoApp extends StatelessWidget {
  const ForexDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Forex Demo Bot',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const ForexHome(),
    );
  }
}

class ForexPair {
  String name;
  double price;
  String signal;

  ForexPair(this.name, this.price, this.signal);
}

class Trade {
  final String pair;
  final String signal;
  final double pnl;
  Trade(this.pair, this.signal, this.pnl);
}

class ForexHome extends StatefulWidget {
  const ForexHome({super.key});

  @override
  State<ForexHome> createState() => _ForexHomeState();
}

class _ForexHomeState extends State<ForexHome> {
  final random = Random();
  bool botOn = false;
  double balance = 10000;
  double totalPnl = 0;
  Timer? timer;

  final pairs = [
    ForexPair('EUR/USD', 1.08500, 'HOLD'),
    ForexPair('GBP/USD', 1.27500, 'HOLD'),
    ForexPair('USD/JPY', 150.200, 'HOLD'),
  ];

  final List<Trade> history = [];

  void startBot() {
    setState(() => botOn = true);
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 3), (_) => updateMarket());
    updateMarket();
  }

  void stopBot() {
    timer?.cancel();
    setState(() => botOn = false);
  }

  void updateMarket() {
    setState(() {
      for (final p in pairs) {
        final change = p.name == 'USD/JPY'
            ? (random.nextDouble() - 0.5) * 0.25
            : (random.nextDouble() - 0.5) * 0.002;

        p.price += change;
        p.signal = ['BUY', 'SELL', 'HOLD'][random.nextInt(3)];
      }
    });
  }

  void demoTrade(ForexPair pair) {
    if (pair.signal == 'HOLD') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('HOLD signal: no demo trade opened')),
      );
      return;
    }

    final pnl = double.parse(
      (((random.nextDouble() - 0.4) * 50)).toStringAsFixed(2),
    );

    setState(() {
      totalPnl += pnl;
      balance = 10000 + totalPnl;
      history.insert(0, Trade(pair.name, pair.signal, pnl));
    });
  }

  Color signalColor(String signal) {
    if (signal == 'BUY') return Colors.green;
    if (signal == 'SELL') return Colors.red;
    return Colors.orange;
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forex Demo Bot'),
        actions: [
          IconButton(onPressed: updateMarket, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('DEMO BALANCE'),
                      Text(
                        '\$${balance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('TOTAL P/L'),
                      Text(
                        totalPnl.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: totalPnl >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                botOn ? Icons.smart_toy : Icons.pause_circle,
                size: 40,
                color: botOn ? Colors.green : Colors.grey,
              ),
              title: Text(botOn ? 'Demo Bot Running' : 'Demo Bot Stopped'),
              subtitle: const Text('Simulated local market data'),
              trailing: FilledButton(
                onPressed: botOn ? stopBot : startBot,
                child: Text(botOn ? 'STOP' : 'START'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'FOREX PAIRS',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          ...pairs.map(
            (p) => Card(
              child: ListTile(
                title: Text(p.name),
                subtitle: Text('Price: ${p.price.toStringAsFixed(p.name == "USD/JPY" ? 3 : 5)}'),
                trailing: SizedBox(
                  width: 110,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        p.signal,
                        style: TextStyle(
                          color: signalColor(p.signal),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 30,
                        child: TextButton(
                          onPressed: () => demoTrade(p),
                          child: const Text('DEMO'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'TRADE HISTORY',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          if (history.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No demo trades yet.'),
              ),
            ),
          ...history.take(10).map(
            (t) => Card(
              child: ListTile(
                title: Text('${t.pair} • ${t.signal}'),
                subtitle: Text('Demo P/L: ${t.pnl.toStringAsFixed(2)}'),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Educational demo only. Prices and signals are simulated. '
            'This app does not place real trades or provide financial advice.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
