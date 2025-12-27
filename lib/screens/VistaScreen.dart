import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class Vistasscreens extends StatelessWidget {
  const Vistasscreens({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Gestión de Gastos",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.cyan.shade800,
        elevation: 4,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: vistas(context),
      ),
    );
  }
}

Widget vistas(BuildContext context) {
  final TextEditingController titulo = TextEditingController();
  final TextEditingController descripcion = TextEditingController();
  final TextEditingController precio = TextEditingController();
  
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Colors.grey.shade300),
  );

  final focusedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Colors.cyan.shade600, width: 2),
  );

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Card(
        elevation: 5,
        shadowColor: Colors.cyan.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.cyan.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.add_shopping_cart_rounded,
                      size: 32,
                      color: Colors.cyan.shade800,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "Nuevo Gasto",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan.shade900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              
              TextField(
                controller: titulo,
                decoration: InputDecoration(
                  labelText: "Título del gasto",
                  labelStyle: TextStyle(color: Colors.cyan.shade800),
                  prefixIcon: Icon(Icons.label, color: Colors.cyan.shade600),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: focusedInputBorder,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 20),
              
              TextField(
                controller: descripcion,
                decoration: InputDecoration(
                  labelText: "Descripción (Opcional)",
                  labelStyle: TextStyle(color: Colors.cyan.shade800),
                  prefixIcon: Icon(Icons.description, color: Colors.cyan.shade600),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: focusedInputBorder,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 20),
              
              TextField(
                controller: precio,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "Monto",
                  labelStyle: TextStyle(color: Colors.cyan.shade800),
                  prefixIcon: Icon(Icons.attach_money, color: Colors.cyan.shade600),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: inputBorder,
                  enabledBorder: inputBorder,
                  focusedBorder: focusedInputBorder,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton.icon(
                  onPressed: () => guardarGasto(titulo.text, descripcion.text, precio.text, context),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text("Registrar Gasto", style: TextStyle(fontSize: 16)),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.cyan.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      const SizedBox(height: 25),

      SizedBox(
        height: 55,
        child: OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/vistatotal'),
          icon: Icon(Icons.receipt_long_rounded, color: Colors.cyan.shade800),
          label: Text("Ver Historial de Gastos", style: TextStyle(color: Colors.cyan.shade800, fontSize: 16)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: Colors.cyan.shade700, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      const SizedBox(height: 20),

      Center(
        child: TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, '/login');
          },
          icon: Icon(Icons.power_settings_new_rounded, color: Colors.red.shade300),
          label: Text("Cerrar Sesión", style: TextStyle(color: Colors.red.shade400)),
        ),
      ),
    ],
  );
}

Future<void> guardarGasto(String t, String d, String p, BuildContext context) async {
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  if (uid != null) {
    if(t.isEmpty || p.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("El título y el precio son obligatorios"),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    DatabaseReference ref = FirebaseDatabase.instance.ref("usuarios/$uid/gastos");

    await ref.push().set({
      "titulo": t,
      "descripcion": d,
      "precio": p,
      "fecha": DateTime.now().toIso8601String(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("¡Gasto guardado exitosamente!"),
        backgroundColor: Colors.cyan.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}