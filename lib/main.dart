import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() => runApp(const QrCarIdApp());

class QrCarIdApp extends StatelessWidget {
  const QrCarIdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QR Car ID',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16B9F2),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Vehicle {
  final String owner;
  final String plate;
  final String make;
  final String model;
  final String phone;

  const Vehicle({
    required this.owner,
    required this.plate,
    required this.make,
    required this.model,
    required this.phone,
  });

  // vCard format: scanners that support contacts can offer to call/save the number.
  String get qrPayload => [
        'BEGIN:VCARD',
        'VERSION:3.0',
        'FN:$owner',
        'ORG:QR Car ID - $make $model',
        'NOTE:Vehicle plate: $plate',
        'TEL;TYPE=CELL:$phone',
        'END:VCARD',
      ].join('\n');
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _owner = TextEditingController();
  final _plate = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _phone = TextEditingController();

  bool _showPhoneConsent = false;
  Vehicle? _vehicle;

  @override
  void dispose() {
    _owner.dispose();
    _plate.dispose();
    _make.dispose();
    _model.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'الحقل ده مطلوب';
    return null;
  }

  void _createQr() {
    if (!_formKey.currentState!.validate()) return;
    if (!_showPhoneConsent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لازم توافق على إظهار رقم الهاتف قبل إنشاء الكود.')),
      );
      return;
    }
    setState(() {
      _vehicle = Vehicle(
        owner: _owner.text.trim(),
        plate: _plate.text.trim(),
        make: _make.text.trim(),
        model: _model.text.trim(),
        phone: _phone.text.trim(),
      );
    });
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Car ID', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Icon(Icons.directions_car_filled, size: 54, color: Color(0xFF16B9F2)),
            const SizedBox(height: 8),
            const Text(
              'هويتك الرقمية لسيارتك',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'سجّل بيانات السيارة وأنشئ QR خاصًا بها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(.7)),
            ),
            const SizedBox(height: 22),
            Card(
              color: const Color(0xFF121E32),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(controller: _owner, validator: _required,
                          decoration: _decoration('اسم صاحب السيارة', Icons.person)),
                      const SizedBox(height: 12),
                      TextFormField(controller: _plate, validator: _required,
                          decoration: _decoration('رقم اللوحة', Icons.confirmation_number)),
                      const SizedBox(height: 12),
                      TextFormField(controller: _make, validator: _required,
                          decoration: _decoration('ماركة السيارة', Icons.directions_car)),
                      const SizedBox(height: 12),
                      TextFormField(controller: _model, validator: _required,
                          decoration: _decoration('موديل السيارة', Icons.info_outline)),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'اكتب رقم الهاتف';
                          if (v.trim().length < 7) return 'راجع رقم الهاتف';
                          return null;
                        },
                        keyboardType: TextInputType.phone,
                        decoration: _decoration('رقم الهاتف', Icons.phone),
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        value: _showPhoneConsent,
                        onChanged: (v) => setState(() => _showPhoneConsent = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('أوافق على إظهار رقم هاتفي لأي شخص يمسح QR'),
                        subtitle: const Text('أي شخص يحصل على نسخة من الكود قد يرى الرقم ويحتفظ به.'),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _createQr,
                          icon: const Icon(Icons.qr_code_2),
                          label: const Text('إنشاء QR للسيارة'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_vehicle != null) ...[
              const SizedBox(height: 20),
              Card(
                color: const Color(0xFF121E32),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const Text('كود السيارة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      QrImageView(
                        data: _vehicle!.qrPayload,
                        version: QrVersions.auto,
                        size: 230,
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.all(12),
                      ),
                      const SizedBox(height: 12),
                      Text('${_vehicle!.make} ${_vehicle!.model}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('اللوحة: ${_vehicle!.plate}'),
                      Text('صاحب السيارة: ${_vehicle!.owner}'),
                      Text('الهاتف: ${_vehicle!.phone}'),
                      const SizedBox(height: 10),
                      const Text(
                        'ملاحظة: هذا نموذج أولي. الكود يحتوي بطاقة اتصال (vCard)، وليس صفحة ويب. '
                        'لعمل صفحة تفتح تلقائيًا عند المسح، نحتاج استضافة وقاعدة بيانات ورابطًا ثابتًا لكل سيارة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.amber, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'نسخة تجريبية: البيانات محفوظة داخل جلسة التطبيق فقط، ولا يوجد تسجيل حسابات أو مزامنة سحابية بعد.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
