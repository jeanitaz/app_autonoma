import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Registro extends StatelessWidget {
  const Registro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.cyan.shade900,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: formulario(context),
        ),
      ),
    );
  }
}

Widget formulario(context) {
  TextEditingController correo = TextEditingController();
  TextEditingController contrasena = TextEditingController();

  return Column(
    children: [
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),
        child: Icon(
          Icons.person_add_rounded,
          size: 60,
          color: Colors.cyan.shade400,
        ),
      ),
      
      const SizedBox(height: 30),

      Text(
        'Crear Cuenta',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.cyan.shade900,
        ),
      ),
      
      const SizedBox(height: 10),
      
      Text(
        'Ingresa tus datos para registrarte',
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 16,
        ),
      ),

      const SizedBox(height: 40),

      TextField(
        controller: correo,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.email_outlined, color: Colors.cyan.shade600),
          hintText: 'Ingresar Correo',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        ),
      ),
      
      const SizedBox(height: 20),
      
      TextField(
        controller: contrasena,
        obscureText: true,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.lock_outline, color: Colors.cyan.shade600),
          hintText: 'Ingresar Contraseña',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        ),
      ),
      
      const SizedBox(height: 40),
      
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => registrar(correo.text, contrasena.text, context),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.cyan,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: const StadiumBorder(),
          ),
          child: const Text(
            'REGISTRARSE',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ],
  );
}

void mostrarAlerta(BuildContext context, String titulo, String mensaje) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          titulo,
          style: TextStyle(color: Colors.cyan.shade800),
        ),
        content: Text(mensaje),
        actions: [
          TextButton(
            child: const Text("OK", style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold)),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> registrar(correo, contrasena, context) async {
  try {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
    Navigator.pushNamed(context, '/login');
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      mostrarAlerta(context, "Atención", "El correo ya está registrado.");
    } else if (e.code == 'weak-password') {
      mostrarAlerta(context, "Seguridad", "La contraseña es muy débil.");
    } else if (e.code == 'invalid-email') {
      mostrarAlerta(context, "Error", "El formato del correo es inválido.");
    } else {
      mostrarAlerta(context, "Error", e.message ?? "Ocurrió un error desconocido.");
    }
  }
}