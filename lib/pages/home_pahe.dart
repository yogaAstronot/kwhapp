import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomePahe extends StatefulWidget {
  const HomePahe({super.key});

  @override
  State<HomePahe> createState() => _HomePaheState();
}

class _HomePaheState extends State<HomePahe> {
  // Warna selaras dengan splash screen
  static final Color _bg = Colors.blueGrey.shade900;
  static final Color _card = Colors.blueGrey.shade800;
  static final Color _field = Colors.blueGrey.shade700.withValues(alpha: 0.6);
  static final Color _accent = Colors.yellow.shade700;

  final _voltController = TextEditingController();
  final _ampereController = TextEditingController();
  final _wattController = TextEditingController();
  final _jamController = TextEditingController();
  final _jumlahController = TextEditingController(text: '1');

  /// true = isi Watt langsung, false = hitung dari Volt x Ampere
  bool _pakaiWatt = false;

  String _selectedTarif = "R-1 (Subsidi) 900 VA";

  final Map<String, double> _tarifList = {
    "R-1 (Subsidi) 450 VA": 415,
    "R-1 (Subsidi) 900 VA": 605,
    "R-1 (Non-Subsidi) 900 VA": 1352,
    "R-1 (Non-Subsidi) 1300-2200 VA": 1444.70,
    "R-2 (3500-5500 VA)": 1699.53,
    "R-3 (>=6600 VA)": 1699.53,
  };

  // Hasil terakhir (disimpan saat menghitung, supaya nota tidak ikut
  // berubah kalau dropdown diganti setelahnya)
  bool _adaHasil = false;
  String _golonganDipakai = '';
  double _tarifDipakai = 0;
  double _dayaWatt = 0;
  double _kwhHarian = 0;
  double _biayaHarian = 0;
  double _biayaBulanan = 0;

  final List<Map<String, dynamic>> _riwayat = [];

  @override
  void dispose() {
    _voltController.dispose();
    _ampereController.dispose();
    _wattController.dispose();
    _jamController.dispose();
    _jumlahController.dispose();
    super.dispose();
  }

  // ---------- Logika ----------

  double _parse(TextEditingController c) {
    return double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade400,
        ),
      );
  }

  void _hitung() {
    FocusScope.of(context).unfocus();

    final jam = _parse(_jamController);
    final jumlah = _parse(_jumlahController);

    double daya;
    if (_pakaiWatt) {
      daya = _parse(_wattController);
      if (daya <= 0) {
        _showError('Isi daya (Watt) dengan benar');
        return;
      }
    } else {
      final volt = _parse(_voltController);
      final ampere = _parse(_ampereController);
      if (volt <= 0 || ampere <= 0) {
        _showError('Isi Volt dan Ampere dengan benar');
        return;
      }
      daya = volt * ampere;
    }

    if (jumlah <= 0) {
      _showError('Jumlah alat minimal 1');
      return;
    }
    if (jam <= 0 || jam > 24) {
      _showError('Jam per hari harus antara 0 dan 24');
      return;
    }

    final tarif = _tarifList[_selectedTarif] ?? 1444.7;
    final kwh = (daya * jumlah * jam) / 1000;
    final biayaHarian = kwh * tarif;
    final biayaBulanan = biayaHarian * 30;

    setState(() {
      _adaHasil = true;
      _golonganDipakai = _selectedTarif;
      _tarifDipakai = tarif;
      _dayaWatt = daya;
      _kwhHarian = kwh;
      _biayaHarian = biayaHarian;
      _biayaBulanan = biayaBulanan;

      _riwayat.insert(0, {
        "kwh": kwh,
        "biaya": biayaBulanan,
        "tarif": _selectedTarif,
        "waktu": DateTime.now(),
      });
      if (_riwayat.length > 10) _riwayat.removeLast();
    });
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    setState(() {
      _voltController.clear();
      _ampereController.clear();
      _wattController.clear();
      _jamController.clear();
      _jumlahController.text = '1';
      _adaHasil = false;
    });
  }

  // ---------- Format ----------

  String _formatRp(double value) {
    final angka = value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (m) => '.',
    );
    return "Rp $angka";
  }

  String _formatJam(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Kalkulator kWh",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              _buildFormCard(),
              if (_adaHasil) ...[
                const SizedBox(height: 20),
                _buildNota(),
              ],
              const SizedBox(height: 24),
              _buildRiwayat(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pilihan cara input daya
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Volt × Ampere')),
                ButtonSegment(value: true, label: Text('Watt langsung')),
              ],
              selected: {_pakaiWatt},
              onSelectionChanged: (s) => setState(() => _pakaiWatt = s.first),
              style: SegmentedButton.styleFrom(
                foregroundColor: Colors.white70,
                selectedForegroundColor: Colors.black,
                selectedBackgroundColor: _accent,
                side: BorderSide(color: Colors.white24),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (_pakaiWatt)
            _buildInput(_wattController, "Daya (Watt)", Icons.flash_on)
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInput(
                    _voltController,
                    "Volt (V)",
                    Icons.flash_on,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInput(
                    _ampereController,
                    "Ampere (A)",
                    Icons.electrical_services,
                  ),
                ),
              ],
            ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildInput(
                  _jumlahController,
                  "Jumlah alat",
                  Icons.devices,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput(
                  _jamController,
                  "Jam per hari",
                  Icons.timer,
                ),
              ),
            ],
          ),

          DropdownButtonFormField<String>(
            value: _selectedTarif,
            isExpanded: true,
            dropdownColor: _card,
            iconEnabledColor: Colors.white70,
            style: const TextStyle(color: Colors.white),
            decoration: _inputDecoration("Golongan tarif"),
            items: _tarifList.keys.map((key) {
              return DropdownMenuItem(
                value: key,
                child: Text(
                  "$key (Rp ${_tarifList[key]!.toStringAsFixed(2)})",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedTarif = value);
            },
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _hitung,
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "Hitung",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNota() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Nota",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Divider(color: Colors.white24, height: 24),
          _notaRow("Golongan", _golonganDipakai),
          _notaRow("Tarif", "Rp ${_tarifDipakai.toStringAsFixed(2)} / kWh"),
          _notaRow("Daya", "${_dayaWatt.toStringAsFixed(0)} Watt"),
          _notaRow("Pemakaian", "${_kwhHarian.toStringAsFixed(2)} kWh / hari"),
          _notaRow("Biaya per hari", _formatRp(_biayaHarian)),
          const Divider(color: Colors.white24, height: 24),
          const Text(
            "Biaya per bulan (30 hari)",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            _formatRp(_biayaBulanan),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: _accent,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Belum termasuk pajak penerangan jalan (PPJ) dan biaya lain, "
                "jadi tagihan asli bisa sedikit lebih tinggi.",
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _notaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.white60)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayat() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                "Riwayat",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (_riwayat.isNotEmpty)
              TextButton(
                onPressed: () => setState(() => _riwayat.clear()),
                child: const Text(
                  "Hapus semua",
                  style: TextStyle(color: Colors.white60),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (_riwayat.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "Belum ada perhitungan. Isi data di atas lalu tekan Hitung.",
              style: TextStyle(color: Colors.white54),
            ),
          ),
        for (var i = 0; i < _riwayat.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: Icon(Icons.receipt_long, color: _accent),
              title: Text(
                _formatRp(_riwayat[i]["biaya"] as double),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                "${(_riwayat[i]["kwh"] as double).toStringAsFixed(2)} kWh/hari"
                    " • ${_riwayat[i]["tarif"]}",
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatJam(_riwayat[i]["waktu"] as DateTime),
                    style: const TextStyle(color: Colors.white54),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    onPressed: () => setState(() => _riwayat.removeAt(i)),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInput(
      TextEditingController controller,
      String label,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        style: const TextStyle(color: Colors.white),
        cursorColor: _accent,
        decoration: _inputDecoration(label).copyWith(
          prefixIcon: Icon(icon, color: Colors.white70),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      floatingLabelStyle: TextStyle(color: _accent),
      filled: true,
      fillColor: _field,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _accent, width: 1.6),
      ),
    );
  }
}
