// import 'package:flutter/material.dart';
//
// class HomePage extends StatefulWidget {
//   const HomePage({super.key});
//
//   @override
//   State<HomePage> createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage> {
//   final TextEditingController dayaController = TextEditingController();
//   final TextEditingController jamController = TextEditingController();
//   final TextEditingController jumlahController = TextEditingController();
//   final TextEditingController tarifController = TextEditingController();
//
//   double hasilKwh = 0;
//   double biaya = 0;
//
//   void hitungKwh() {
//     double daya = double.tryParse(dayaController.text) ?? 0;
//     double jam = double.tryParse(jamController.text) ?? 0;
//     double jumlah = double.tryParse(jumlahController.text) ?? 1;
//     double tarif = double.tryParse(tarifController.text) ?? 1444.7;
//
//     setState(() {
//       double totalDaya = daya * jumlah;
//       hasilKwh = (totalDaya * jam) / 1000;
//       biaya = hasilKwh * tarif;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blueGrey.shade900,
//       appBar: AppBar(
//         backgroundColor: Colors.blueGrey.shade900,
//         title: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text("Kalkulator kWh", style: TextStyle(color: Colors.white)),
//           ],
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20),
//         child: Card(
//           color: Colors.blueGrey.shade900,
//           child: Column(
//             children: [
//               // DAYA
//               TextField(
//                 controller: dayaController,
//                 keyboardType: TextInputType.number,
//                 style: TextStyle(color: Colors.white),
//                 decoration: InputDecoration(
//                   labelText: "Daya per Perangkat (Watt)",
//                   filled: true,
//                   fillColor: Colors.grey,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   prefixIcon: Icon(Icons.flash_on, color: Colors.yellow),
//                 ),
//               ),
//               SizedBox(height: 15),
//               // JUMLAH PERANGKAT
//               TextField(
//                 controller: jumlahController,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   labelText: "Jumlah Perangkat",
//                   filled: true,
//                   fillColor: Colors.grey,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   prefixIcon: Icon(Icons.devices, color: Colors.white),
//                 ),
//               ),
//               SizedBox(height: 15),
//               // JAM
//               TextField(
//                 controller: jamController,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   labelText: "Lama Pemakaian (Jam)",
//                   filled: true,
//                   fillColor: Colors.grey,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   prefixIcon: Icon(Icons.timer, color: Colors.white),
//                 ),
//               ),
//               SizedBox(height: 15),
//               // TARIF
//               TextField(
//                 controller: tarifController,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   labelText: "Tarif per kWh (Rp)",
//                   filled: true,
//                   fillColor: Colors.grey,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   prefixIcon: Icon(Icons.attach_money, color: Colors.green),
//                 ),
//               ),
//               SizedBox(height: 25),
//               // BUTTON
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: hitungKwh,
//                   style: ElevatedButton.styleFrom(
//                     padding: EdgeInsets.symmetric(vertical: 15),
//                     backgroundColor: Colors.grey,
//                   ),
//                   child: Text(
//                     "Hitung",
//                     style: TextStyle(fontSize: 18, color: Colors.white),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 25),
//               Card(
//                 elevation: 5,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(100),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text("NOTA", style: TextStyle(fontSize: 50)),
//                       Text(
//                         "Hasil Perhitungan",
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Divider(),
//                       Text(
//                         "Konsumsi Energi: ${hasilKwh.toString()} kWh",
//                         style: TextStyle(fontSize: 16),
//                       ),
//                       SizedBox(height: 5),
//                       Text(
//                         "Estimasi Biaya: Rp ${biaya.toString()}",
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: Colors.green,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(height: 15),
//                       Text(
//                         "Detail Input:",
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 5),
//                       Text("Daya per perangkat: ${dayaController.text} Watt"),
//                       Text("Jumlah perangkat: ${jumlahController.text} unit"),
//                       Text("Lama pemakaian: ${jamController.text} jam"),
//                       Text("Tarif listrik: Rp ${tarifController.text} / kWh"),
//                       SizedBox(height: 15),
//                       Text(
//                         "Perhitungan:",
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 5),
//                       Text(
//                         "Total daya = daya × jumlah\n"
//                         "= ${dayaController.text} × ${jumlahController.text}",
//                       ),
//                       SizedBox(height: 5),
//                       Text(
//                         "kWh = (total daya × jam) / 1000\n"
//                         "= (${dayaController.text} × ${jumlahController.text} × ${jamController.text}) / 1000",
//                       ),
//                       SizedBox(height: 15),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
