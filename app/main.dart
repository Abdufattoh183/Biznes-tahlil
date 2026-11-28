// ============================================================
//  "Biznes Tahlil va Prognoz" — Flutter (Material 3)
//  Faqat bitta fayl: lib/main.dart  |  Tashqi paketlar kerak emas
//
//  Ishga tushirish:
//    flutter create biznes_tahlil
//    lib/main.dart faylini shu fayl bilan almashtiring
//    flutter run
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const BiznesApp());

// ------------------------------------------------------------
//  ILOVA
// ------------------------------------------------------------
class BiznesApp extends StatelessWidget {
  const BiznesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biznes Tahlil va Prognoz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
      ),
      home: const HomeShell(),
    );
  }
}

// ------------------------------------------------------------
//  UMUMIY YORDAMCHI FUNKSIYALAR
// ------------------------------------------------------------

/// Raqamni "1 234 567,89" ko'rinishida chiqaradi.
String fmtNum(double v, [int dec = 0]) {
  if (v.isNaN || v.isInfinite) return '—';
  final s = v.abs().toStringAsFixed(dec);
  final parts = s.split('.');
  final intPart = parts[0];
  final buf = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(' ');
    buf.write(intPart[i]);
  }
  var res = buf.toString();
  if (dec > 0) res += ',${parts[1]}';
  final isZero = double.parse(s) == 0;
  if (v < 0 && !isZero) res = '-$res';
  return res;
}

/// Ishora bilan: +1 234 yoki -1 234
String fmtSigned(double v, [int dec = 0]) {
  if (v.isNaN || v.isInfinite) return '—';
  final t = fmtNum(v, dec);
  if (v > 0 && !t.startsWith('-')) return '+$t';
  return t;
}

String fmtSom(double v, [int dec = 0]) => '${fmtNum(v, dec)} so\'m';

String fmtSomSigned(double v, [int dec = 0]) => '${fmtSigned(v, dec)} so\'m';

String fmtPctSigned(double? v, [int dec = 2]) {
  if (v == null) return '—';
  return '${fmtSigned(v, dec)}%';
}

double? parseNum(String s) {
  final t = s.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

double halfWidth(BuildContext c) =>
    (MediaQuery.of(c).size.width - 32 - 12) / 2;

double fullWidth(BuildContext c) => MediaQuery.of(c).size.width - 32;

/// Rangli ko'rsatkich kartochkasi.
Widget metricTile(
  BuildContext context, {
  required String label,
  required String value,
  required IconData icon,
  required MaterialColor color,
  bool full = false,
}) {
  return SizedBox(
    width: full ? fullWidth(context) : halfWidth(context),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color.shade700),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: color.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color.shade900,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget sectionTitle(BuildContext context, String text, {IconData? icon}) {
  return Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

Widget inputField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  String? hint,
  String? suffix,
  TextInputType keyboardType =
      const TextInputType.numberWithOptions(decimal: true),
  List<TextInputFormatter>? formatters,
}) {
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    inputFormatters: formatters,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

Widget errorCard(BuildContext context, String message) {
  final cs = Theme.of(context).colorScheme;
  return Card(
    color: cs.errorContainer,
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: cs.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: TextStyle(color: cs.onErrorContainer)),
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------
//  ASOSIY EKRAN (BottomNavigationBar)
// ------------------------------------------------------------
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Biznes Tahlil va Prognoz',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: IndexedStack(
          index: _index,
          children: const [
            SalesForecastPage(),
            ProfitPage(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.show_chart),
              label: 'Savdo Prognozi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline),
              label: "Foyda va +1% Ta'sir",
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
//  1-BO'LIM: SAVDO PROGNOZI
// ============================================================
class _SalesResult {
  final int n;
  final double total;
  final double avg;
  final double avgGrowth;
  final double a;
  final double b;
  final double r2;
  final List<double> forecasts; // 0 ga tuzatilgan
  final List<bool> clipped; // manfiy chiqqanlar

  _SalesResult({
    required this.n,
    required this.total,
    required this.avg,
    required this.avgGrowth,
    required this.a,
    required this.b,
    required this.r2,
    required this.forecasts,
    required this.clipped,
  });
}

class SalesForecastPage extends StatefulWidget {
  const SalesForecastPage({super.key});

  @override
  State<SalesForecastPage> createState() => _SalesForecastPageState();
}

class _SalesForecastPageState extends State<SalesForecastPage> {
  final TextEditingController _ctrl =
      TextEditingController(text: '100, 115, 110, 130, 145');
  double _months = 3;
  String? _error;
  _SalesResult? _result;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();

    final rawParts = _ctrl.text
        .split(RegExp(r'[,;\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final values = <double>[];
    for (final p in rawParts) {
      final v = double.tryParse(p.replaceAll(' ', ''));
      if (v == null) {
        setState(() {
          _result = null;
          _error =
              '"$p" — bu raqam emas. Raqamlarni vergul bilan ajrating, kasr uchun nuqta ishlating (masalan: 100, 115.5, 130).';
        });
        return;
      }
      if (v < 0) {
        setState(() {
          _result = null;
          _error = 'Savdo raqami manfiy bo\'lishi mumkin emas: $p';
        });
        return;
      }
      values.add(v);
    }

    if (values.length < 2) {
      setState(() {
        _result = null;
        _error =
            'Prognoz uchun kamida 2 ta oylik savdo raqamini kiriting (masalan: 100, 115, 110).';
      });
      return;
    }

    final n = values.length;
    final total = values.fold<double>(0, (s, e) => s + e);
    final avg = total / n;

    // O'rtacha o'sish foizi (oydan-oyga o'zgarishlarning o'rtachasi)
    double growthSum = 0;
    int growthCount = 0;
    for (int i = 1; i < n; i++) {
      if (values[i - 1] != 0) {
        growthSum += (values[i] - values[i - 1]) / values[i - 1] * 100;
        growthCount++;
      }
    }
    final avgGrowth = growthCount == 0 ? 0.0 : growthSum / growthCount;

    // Eng kichik kvadratlar usuli: y = a + b*x, x = 1..n
    double sx = 0, sy = 0, sxy = 0, sxx = 0;
    for (int i = 0; i < n; i++) {
      final x = (i + 1).toDouble();
      final y = values[i];
      sx += x;
      sy += y;
      sxy += x * y;
      sxx += x * x;
    }
    final denom = n * sxx - sx * sx;
    final b = denom == 0 ? 0.0 : (n * sxy - sx * sy) / denom;
    final a = (sy - b * sx) / n;

    // Aniqlik koeffitsiyenti R^2
    double ssTot = 0, ssRes = 0;
    for (int i = 0; i < n; i++) {
      final x = (i + 1).toDouble();
      final fit = a + b * x;
      ssTot += (values[i] - avg) * (values[i] - avg);
      ssRes += (values[i] - fit) * (values[i] - fit);
    }
    final r2 = ssTot == 0 ? 1.0 : 1 - ssRes / ssTot;

    // Prognoz
    final m = _months.round();
    final forecasts = <double>[];
    final clipped = <bool>[];
    for (int k = 1; k <= m; k++) {
      final x = (n + k).toDouble();
      final y = a + b * x;
      if (y < 0) {
        forecasts.add(0);
        clipped.add(true);
      } else {
        forecasts.add(y);
        clipped.add(false);
      }
    }

    setState(() {
      _error = null;
      _result = _SalesResult(
        n: n,
        total: total,
        avg: avg,
        avgGrowth: avgGrowth,
        a: a,
        b: b,
        r2: r2,
        forecasts: forecasts,
        clipped: clipped,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Ma'lumotlarni kiriting",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                inputField(
                  controller: _ctrl,
                  label: "O'tgan oylar savdosi",
                  hint: '100, 115, 110, 130, 145',
                  icon: Icons.edit_note,
                  keyboardType: TextInputType.text,
                  formatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,;\s]')),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Raqamlarni vergul bilan ajrating (eski oydan yangisiga qarab).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Prognoz muddati: ${_months.round()} oy',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _months,
                  min: 1,
                  max: 12,
                  divisions: 11,
                  label: '${_months.round()} oy',
                  onChanged: (v) => setState(() => _months = v),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Hisoblash',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          errorCard(context, _error!),
        ],
        if (res != null) ..._buildResults(context, res),
        const SizedBox(height: 24),
      ],
    );
  }

  List<Widget> _buildResults(BuildContext context, _SalesResult r) {
    final bool up = r.b > 1e-9 * (r.avg.abs() + 1);
    final bool down = r.b < -1e-9 * (r.avg.abs() + 1);

    final MaterialColor trendColor =
        up ? Colors.green : (down ? Colors.red : Colors.blueGrey);
    final IconData trendIcon = up
        ? Icons.trending_up
        : (down ? Icons.trending_down : Icons.trending_flat);
    final String trendTitle = up
        ? "Trend holati: O'SUVCHI"
        : (down ? 'Trend holati: PASAYUVCHI' : 'Trend holati: BARQAROR');
    final String trendSub = up
        ? "Savdo har oyda o'rtacha ${fmtNum(r.b.abs(), 2)} birlikka oshmoqda."
        : (down
            ? 'Savdo har oyda o\'rtacha ${fmtNum(r.b.abs(), 2)} birlikka kamaymoqda.'
            : "Savdo deyarli o'zgarmayapti.");

    final String sign = r.b >= 0 ? '+' : '-';
    final String equation =
        'y = ${fmtNum(r.a, 2)} $sign ${fmtNum(r.b.abs(), 2)} · x';

    final double maxForecast = r.forecasts.fold<double>(
        0, (m, e) => e > m ? e : m);

    return [
      sectionTitle(context, 'Asosiy ko\'rsatkichlar', icon: Icons.analytics),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          metricTile(
            context,
            label: 'Jami savdo',
            value: fmtNum(r.total, 2),
            icon: Icons.summarize_outlined,
            color: Colors.indigo,
          ),
          metricTile(
            context,
            label: "O'rtacha oylik savdo",
            value: fmtNum(r.avg, 2),
            icon: Icons.bar_chart,
            color: Colors.teal,
          ),
          metricTile(
            context,
            label: "O'rtacha o'sish (oyiga)",
            value: fmtPctSigned(r.avgGrowth, 2),
            icon: r.avgGrowth >= 0 ? Icons.north_east : Icons.south_east,
            color: r.avgGrowth >= 0 ? Colors.green : Colors.red,
            full: true,
          ),
        ],
      ),
      sectionTitle(context, 'Trend tahlili (Eng kichik kvadratlar usuli)',
          icon: Icons.timeline),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: trendColor.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: trendColor.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(trendIcon, size: 36, color: trendColor.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trendTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: trendColor.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trendSub,
                        style: TextStyle(color: trendColor.shade900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: trendColor.shade200, height: 1),
            const SizedBox(height: 12),
            Text(
              'Chiziqli regressiya tenglamasi:',
              style: TextStyle(color: trendColor.shade800, fontSize: 12.5),
            ),
            const SizedBox(height: 4),
            Text(
              equation,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: trendColor.shade900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Aniqlik koeffitsiyenti R² = ${fmtNum(r.r2, 3)}   (x = oy tartib raqami, 1 dan ${r.n} gacha)',
              style: TextStyle(color: trendColor.shade800, fontSize: 12.5),
            ),
          ],
        ),
      ),
      sectionTitle(context, 'Kelgusi oylar prognozi',
          icon: Icons.auto_graph),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: List.generate(r.forecasts.length, (i) {
          final value = r.forecasts[i];
          final ratio = maxForecast <= 0 ? 0.0 : value / maxForecast;
          final cs = Theme.of(context).colorScheme;
          return SizedBox(
            width: halfWidth(context),
            child: Card(
              color: cs.primaryContainer,
              elevation: 0,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.event_available,
                            size: 18, color: cs.onPrimaryContainer),
                        const SizedBox(width: 6),
                        Text(
                          '${r.n + i + 1}-oy prognozi',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        fmtNum(value, 2),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                      ),
                    ),
                    if (r.clipped[i]) ...[
                      const SizedBox(height: 6),
                      Text(
                        "Manfiy chiqdi, 0 deb olindi",
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    ];
  }
}

// ============================================================
//  2-BO'LIM: FOYDA VA +1% TA'SIR
// ============================================================
class _ProfitData {
  final double p; // sotish narxi
  final double v; // tannarx (o'zgaruvchan xarajat)
  final double f; // doimiy xarajat
  final double q; // sotuv soni

  _ProfitData(this.p, this.v, this.f, this.q);

  double get revenue => p * q;
  double get variableCost => v * q;
  double get totalCost => variableCost + f;
  double get profit => revenue - totalCost;

  /// Koeffitsiyentlar bilan sof foyda: narx, tannarx, doimiy xarajat, hajm.
  double profitWith({
    double pm = 1,
    double vm = 1,
    double fm = 1,
    double qm = 1,
  }) {
    return (p * pm - v * vm) * (q * qm) - f * fm;
  }
}

class _SensItem {
  final String title;
  final IconData icon;
  final double newProfit;
  _SensItem(this.title, this.icon, this.newProfit);
}

class ProfitPage extends StatefulWidget {
  const ProfitPage({super.key});

  @override
  State<ProfitPage> createState() => _ProfitPageState();
}

class _ProfitPageState extends State<ProfitPage> {
  final TextEditingController _priceCtrl = TextEditingController(text: '15000');
  final TextEditingController _costCtrl = TextEditingController(text: '9000');
  final TextEditingController _fixedCtrl =
      TextEditingController(text: '5000000');
  final TextEditingController _qtyCtrl = TextEditingController(text: '1200');

  String? _error;
  _ProfitData? _data;
  double _pricePct = 0; // -20 ... +50

  @override
  void dispose() {
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _fixedCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _analyze() {
    FocusScope.of(context).unfocus();

    final p = parseNum(_priceCtrl.text);
    final v = parseNum(_costCtrl.text);
    final f = parseNum(_fixedCtrl.text);
    final q = parseNum(_qtyCtrl.text);

    if (p == null || v == null || f == null || q == null) {
      setState(() {
        _data = null;
        _error = "Iltimos, to'rtala maydonni ham raqam bilan to'ldiring.";
      });
      return;
    }
    if (p < 0 || v < 0 || f < 0 || q < 0) {
      setState(() {
        _data = null;
        _error = "Raqamlar manfiy bo'lishi mumkin emas.";
      });
      return;
    }

    setState(() {
      _error = null;
      _data = _ProfitData(p, v, f, q);
      _pricePct = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Ma'lumotlarni kiriting",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                inputField(
                  controller: _priceCtrl,
                  label: '1 dona mahsulot sotish narxi',
                  icon: Icons.sell_outlined,
                  suffix: "so'm",
                ),
                const SizedBox(height: 12),
                inputField(
                  controller: _costCtrl,
                  label: '1 dona mahsulot tannarxi',
                  icon: Icons.inventory_2_outlined,
                  suffix: "so'm",
                ),
                const SizedBox(height: 12),
                inputField(
                  controller: _fixedCtrl,
                  label: 'Oylik doimiy xarajatlar (ijara, oylik...)',
                  icon: Icons.home_work_outlined,
                  suffix: "so'm",
                ),
                const SizedBox(height: 12),
                inputField(
                  controller: _qtyCtrl,
                  label: 'Oylik sotuv soni',
                  icon: Icons.shopping_cart_outlined,
                  suffix: 'dona',
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _analyze,
                    icon: const Icon(Icons.insights),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Tahlil qilish',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          errorCard(context, _error!),
        ],
        if (d != null) ..._buildResults(context, d),
        const SizedBox(height: 24),
      ],
    );
  }

  List<Widget> _buildResults(BuildContext context, _ProfitData d) {
    final profit = d.profit;
    final bool profitable = profit >= 0;

    // Zararsizlik nuqtasi
    final double cm = d.p - d.v; // 1 dona hissasi (marjinal foyda)
    final bool hasBreakEven = cm > 0;
    final double beQty = hasBreakEven ? d.f / cm : 0;
    final double beSum = hasBreakEven ? beQty * d.p : 0;
    double? safety;
    if (hasBreakEven && d.q > 0) {
      safety = (d.q - beQty) / d.q * 100;
    }

    // Sezuvchanlik: +1%
    final items = <_SensItem>[
      _SensItem('Sotish narxi +1%', Icons.sell, d.profitWith(pm: 1.01)),
      _SensItem('Sotuv hajmi +1%', Icons.shopping_bag, d.profitWith(qm: 1.01)),
      _SensItem('Tannarx +1%', Icons.inventory_2, d.profitWith(vm: 1.01)),
      _SensItem('Doimiy xarajat +1%', Icons.home_work, d.profitWith(fm: 1.01)),
    ];

    // Slayder simulyatsiyasi
    final double mult = 1 + _pricePct / 100;
    final double newPrice = d.p * mult;
    final double newRevenue = newPrice * d.q;
    final double newProfit = d.profitWith(pm: mult);
    final double diff = newProfit - profit;
    final double? diffPct = profit == 0 ? null : diff / profit.abs() * 100;
    final bool newPositive = newProfit >= 0;

    return [
      sectionTitle(context, 'Moliyaviy natija', icon: Icons.account_balance_wallet),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          metricTile(
            context,
            label: 'Oylik tushum',
            value: fmtSom(d.revenue),
            icon: Icons.payments_outlined,
            color: Colors.indigo,
          ),
          metricTile(
            context,
            label: 'Jami xarajat',
            value: fmtSom(d.totalCost),
            icon: Icons.receipt_long_outlined,
            color: Colors.orange,
          ),
          metricTile(
            context,
            label: profitable ? 'SOF FOYDA' : 'SOF ZARAR',
            value: fmtSom(profit),
            icon: profitable ? Icons.trending_up : Icons.trending_down,
            color: profitable ? Colors.green : Colors.red,
            full: true,
          ),
        ],
      ),
      sectionTitle(context, 'Zararsizlik nuqtasi (Break-even)', icon: Icons.balance),
      if (hasBreakEven)
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            metricTile(
              context,
              label: 'Zararsizlik: dona',
              value:
                  '${fmtNum(beQty, 1)} dona (≈ ${fmtNum(beQty.ceilToDouble())})',
              icon: Icons.flag_outlined,
              color: Colors.deepPurple,
              full: true,
            ),
            metricTile(
              context,
              label: 'Zararsizlik: summa',
              value: fmtSom(beSum),
              icon: Icons.attach_money,
              color: Colors.purple,
            ),
            metricTile(
              context,
              label: 'Xavfsizlik zahirasi',
              value: safety == null
                  ? '—'
                  : '${fmtNum(safety, 1)}%',
              icon: Icons.shield_outlined,
              color: (safety != null && safety >= 0)
                  ? Colors.teal
                  : Colors.red,
            ),
          ],
        )
      else
        errorCard(
          context,
          "Sotish narxi tannarxdan baland bo'lmagani uchun zararsizlik nuqtasi mavjud emas (har bir dona zarar keltiradi).",
        ),
      sectionTitle(context, "Sezuvchanlik tahlili (+1% o'zgarish ta'siri)",
          icon: Icons.tune),
      ...items.map((it) => _sensCard(context, it, profit)),
      sectionTitle(context, 'Narx simulyatori (Slayder)', icon: Icons.slideshow),
      _sliderCard(
        context,
        d: d,
        newPrice: newPrice,
        newRevenue: newRevenue,
        newProfit: newProfit,
        diff: diff,
        diffPct: diffPct,
        newPositive: newPositive,
      ),
      const SizedBox(height: 6),
      Text(
        "Eslatma: foiz o'zgarish bazaviy sof foydaning absolyut qiymatiga nisbatan hisoblanadi. Sof foyda 0 bo'lsa, foiz hisoblanmaydi (—).",
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ];
  }

  Widget _sensCard(BuildContext context, _SensItem it, double baseProfit) {
    final delta = it.newProfit - baseProfit;
    final double? pct =
        baseProfit == 0 ? null : delta / baseProfit.abs() * 100;
    final bool good = delta > 0;
    final bool bad = delta < 0;
    final MaterialColor c =
        good ? Colors.green : (bad ? Colors.red : Colors.blueGrey);
    final IconData arrow = good
        ? Icons.arrow_upward
        : (bad ? Icons.arrow_downward : Icons.remove);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.shade100),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: c.shade100,
              child: Icon(it.icon, color: c.shade800),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    it.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: c.shade900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Sof foyda ${fmtSom(baseProfit)} → ${fmtSom(it.newProfit)}",
                    style: TextStyle(color: c.shade800, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(arrow, size: 16, color: c.shade800),
                    const SizedBox(width: 2),
                    Text(
                      fmtPctSigned(pct, 2),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: c.shade900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  fmtSomSigned(delta),
                  style: TextStyle(color: c.shade800, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sliderCard(
    BuildContext context, {
    required _ProfitData d,
    required double newPrice,
    required double newRevenue,
    required double newProfit,
    required double diff,
    required double? diffPct,
    required bool newPositive,
  }) {
    final cs = Theme.of(context).colorScheme;
    final MaterialColor c = newPositive ? Colors.green : Colors.red;
    final MaterialColor dc =
        diff > 0 ? Colors.green : (diff < 0 ? Colors.red : Colors.blueGrey);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Sotish narxini o\'zgartirib ko\'ring',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${fmtSigned(_pricePct, 0)}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _pricePct,
              min: -20,
              max: 50,
              divisions: 70,
              label: '${fmtSigned(_pricePct, 0)}%',
              onChanged: (v) => setState(() => _pricePct = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('-20%', style: TextStyle(fontSize: 12)),
                Text('0%', style: TextStyle(fontSize: 12)),
                Text('+50%', style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Yangi narx:',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${fmtSom(d.p)} → ${fmtSom(newPrice)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Yangi oylik tushum:',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  fmtSom(newRevenue),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    newPositive ? 'Yangi sof foyda' : 'Yangi sof zarar',
                    style: TextStyle(color: c.shade800, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      fmtSom(newProfit),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: c.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        diff > 0
                            ? Icons.arrow_upward
                            : (diff < 0
                                ? Icons.arrow_downward
                                : Icons.remove),
                        size: 18,
                        color: dc.shade800,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Farq: ${fmtSomSigned(diff)}  (${fmtPctSigned(diffPct, 2)})',
                          style: TextStyle(
                            color: dc.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _pricePct = 0),
                icon: const Icon(Icons.restart_alt),
                label: const Text('0% ga qaytarish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
