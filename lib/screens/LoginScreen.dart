import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.cyan.shade900,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: formulario(context),
        ),
      ),
    );
  }
}

Widget formulario(BuildContext context) {
  TextEditingController correo = TextEditingController();
  TextEditingController contrasena = TextEditingController();

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Colors.grey.shade300),
  );

  final focusedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: Colors.cyan.shade600, width: 2),
  );

  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.cyan.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.lock_person_rounded,
          size: 60,
          color: Colors.cyan.shade800,
        ),
      ),
      
      const SizedBox(height: 30),

      Card(
        elevation: 5,
        shadowColor: Colors.cyan.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Bienvenido",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan.shade900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Inicia sesión para continuar",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              
              const SizedBox(height: 30),

              TextField(
                controller: correo,
                decoration: InputDecoration(
                  labelText: "Correo Electrónico",
                  labelStyle: TextStyle(color: Colors.cyan.shade800),
                  prefixIcon: Icon(Icons.email_outlined, color: Colors.cyan.shade600),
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
                controller: contrasena,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Contraseña",
                  labelStyle: TextStyle(color: Colors.cyan.shade800),
                  prefixIcon: Icon(Icons.lock_outline, color: Colors.cyan.shade600),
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
                height: 55,
                child: FilledButton(
                  onPressed: () => login(correo.text, contrasena.text, context),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.cyan.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'INICIAR SESIÓN',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Future<void> login(String correo, String contrasena, BuildContext context) async {
  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );

    if (context.mounted) {
      Navigator.pushNamed(context, '/vistas');
    }

  } on FirebaseAuthException catch (e) {
    String mensaje = "Ocurrió un error";

    if (e.code == 'user-not-found') {
      mensaje = "No existe un usuario con ese correo.";
    } else if (e.code == 'wrong-password') {
      mensaje = "Contraseña incorrecta.";
    } else if (e.code == 'invalid-email') {
      mensaje = "El formato del correo no es válido.";
    } else {
      mensaje = e.message ?? "Error desconocido";
    }

    if (context.mounted) {
      mostrarAlerta(context, mensaje);
    }
  }
}

void mostrarAlerta(BuildContext context, String mensaje) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Error de acceso",
          style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.bold),
        ),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              'Aceptar',
              style: TextStyle(color: Colors.cyan.shade800, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    },
  );
}