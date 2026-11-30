// import 'package:flutter/material.dart';
//
// class WattPage extends StatefulWidget {
//   const WattPage({super.key});
//
//   @override
//   State<WattPage> createState() => _WattpageState();
// }
//
// class _WattpageState extends State<WattPage> {
//   final TextEditingController dayaController = TextEditingController();
//   final TextEditingController jamController = TextEditingController();
//   final TextEditingController jumlahController = TextEditingController();
//   final TextEditingController tarifController = TextEditingController();
//
//   double hasilKwh = 0;
//   double biaya = 0;
//   double subsidiPersen = 0;
//
//   List<Map<String, dynamic>> riwayat = [];
//
//   void hitungKwh() {
//     double daya = double.tryParse(dayaController.text) ?? 0;
//     double jam = double.tryParse(jamController.text) ?? 0;
//     double jumlah = double.tryParse(jumlahController.text) ?? 1;
//     double tarif = double.tryParse(tarifController.text) ?? 1444.7;
//
//     double totalDaya = daya * jumlah;
//     double kwh = (totalDaya * jam) / 1000;
//     double biayaAwal = kwh * tarif;
//     double potongan = biayaAwal * subsidiPersen;
//     double totalBiaya = biayaAwal - potongan;
//
//     setState(() {
//       hasilKwh = kwh;
//       biaya = totalBiaya;
//
//       riwayat.insert(0, {
//         "kwh": kwh,
//         "biaya": totalBiaya,
//         "subsidi": subsidiPersen,
//         "waktu": DateTime.now(),
//       });
//     });
//   }
//
//   String formatRp(double value) {
//     return "Rp ${value.toStringAsFixed(0)}";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.grey[900],
//         elevation: 0,
//         title: const Text(
//           "Kalkulator Listrik",
//           style: TextStyle(color: Colors.white),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             // INPUT CARD
//             Card(
//               color: Colors.grey[900],
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     buildInput(dayaController, "Daya (Watt)", Icons.flash_on),
//                     buildInput(jumlahController, "Jumlah", Icons.devices),
//                     buildInput(jamController, "Jam", Icons.timer),
//                     buildInput(tarifController, "Tarif", Icons.attach_money),
//                     const SizedBox(height: 10),
//                     DropdownButtonFormField<double>(
//                       dropdownColor: Colors.grey[900],
//                       value: subsidiPersen,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: inputDecoration("Pilih Subsidi"),
//                       items: const [
//                         DropdownMenuItem(
//                           value: 0,
//                           child: Text(
//                             "0%",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DropdownMenuItem(
//                           value: 0.25,
//                           child: Text(
//                             "25%",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                         DropdownMenuItem(
//                           value: 0.5,
//                           child: Text(
//                             "50%",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ],
//                       onChanged: (value) {
//                         setState(() {
//                           subsidiPersen = value ?? 0;
//                         });
//                       },
//                     ),
//
//                     const SizedBox(height: 15),
//
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: hitungKwh,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.grey[800],
//                           padding: const EdgeInsets.all(14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(15),
//                           ),
//                         ),
//                         child: const Text(
//                           "Hitung",
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             // HASIL / NOTA
//             if (hasilKwh > 0)
//               Card(
//                 color: Colors.grey[850],
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         "NOTA",
//                         style: TextStyle(
//                           fontSize: 22,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Divider(color: Colors.grey),
//
//                       Text(
//                         "Energi: ${hasilKwh.toStringAsFixed(2)} kWh",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//
//                       Text(
//                         "Biaya: ${formatRp(biaya)}",
//                         style: const TextStyle(
//                           color: Colors.greenAccent,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//
//                       Text(
//                         "Subsidi: ${(subsidiPersen * 100).toStringAsFixed(0)}%",
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//             const SizedBox(height: 20),
//
//             // RIWAYAT
//             const Align(
//               alignment: Alignment.centerLeft,
//               child: Text(
//                 "Riwayat",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             ...riwayat.map(
//               (item) => Card(
//                 color: Colors.grey[900],
//                 child: ListTile(
//                   leading: const Icon(Icons.receipt, color: Colors.white),
//                   title: Text(
//                     formatRp(item["biaya"]),
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                   subtitle: Text(
//                     "${item["kwh"].toStringAsFixed(2)} kWh • ${(item["subsidi"] * 100).toStringAsFixed(0)}%",
//                     style: const TextStyle(color: Colors.white70),
//                   ),
//                   trailing: Text(
//                     "${item["waktu"].hour}:${item["waktu"].minute}",
//                     style: const TextStyle(color: Colors.white54),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // INPUT FIELD
//   Widget buildInput(
//     TextEditingController controller,
//     String hint,
//     IconData icon,
//   ) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         style: const TextStyle(color: Colors.white),
//         decoration: inputDecoration(
//           hint,
//         ).copyWith(prefixIcon: Icon(icon, color: Colors.white70)),
//       ),
//     );
//   }
//
//   // INPUT DECORATION
//   InputDecoration inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(color: Colors.white54),
//       filled: true,
//       fillColor: Colors.grey[850],
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(15),
//         borderSide: BorderSide.none,
//       ),
//     );
//   }
// }
